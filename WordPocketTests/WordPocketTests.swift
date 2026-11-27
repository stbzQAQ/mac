//
//  WordPocketTests.swift
//  随身记单词 - 单元测试
//
//  覆盖三类核心逻辑：
//  1. 数据解析容错（JSON 字段缺失 / 类型错误 / 空数据）
//  2. 业务规则（艾宾浩斯复习推进、重复添加校验、筛选与搜索）
//  3. 账号体系（注册校验、登录、密码摘要）
//

import XCTest
@testable import WordPocket

class WordPocketTests: XCTestCase {

    // MARK: - 一、单词模型解析

    /// 完整字段可正常解析
    func testWordParseFullDictionary() {
        let dict: [String: Any] = [
            "id": "A1",
            "spelling": "abandon",
            "phonetic": "/əˈbændən/",
            "meaning": "v. 放弃",
            "example": "He abandoned the plan.",
            "level": 3,
            "category": "四级核心",
            "createdAt": 1700000000.0,
            "mastered": false,
            "wrongCount": 2,
            "stage": 2,
            "nextReview": 1700000000.0,
            "wrongReason": "部分遗忘"
        ]
        let word = Word(dictionary: dict)
        XCTAssertNotNil(word)
        XCTAssertEqual(word?.spelling, "abandon")
        XCTAssertEqual(word?.phonetic, "/əˈbændən/")
        XCTAssertEqual(word?.level, 3)
        XCTAssertEqual(word?.stage, 2)
        XCTAssertEqual(word?.wrongCount, 2)
        XCTAssertEqual(word?.wrongReason, "部分遗忘")
        XCTAssertEqual(word?.levelType.title, "困难")
    }

    /// 字段缺失时应回退默认值而不是崩溃
    func testWordParseMissingFields() {
        let word = Word(dictionary: ["spelling": "apple"])
        XCTAssertNotNil(word)
        XCTAssertEqual(word?.meaning, "暂无释义")
        XCTAssertEqual(word?.phonetic, "")
        XCTAssertEqual(word?.level, 1)
        XCTAssertEqual(word?.isMastered, false)
        XCTAssertEqual(word?.stage, 0)
        // 分类缺失时落到默认分类
        XCTAssertEqual(word?.category, WordCategory.daily.rawValue)
    }

    /// 拼写为空或字段类型非法时返回 nil，不产生脏数据
    func testWordParseInvalidInput() {
        XCTAssertNil(Word(dictionary: ["meaning": "没有拼写"]))
        XCTAssertNil(Word(dictionary: ["spelling": "   "]))
        XCTAssertNil(Word(dictionary: ["spelling": 12345]))
    }

    /// 星级越界会被钳制在 1~3
    func testWordLevelClamp() {
        XCTAssertEqual(Word(dictionary: ["spelling": "a", "level": 9])?.level, 3)
        XCTAssertEqual(Word(dictionary: ["spelling": "b", "level": 0])?.level, 1)
        XCTAssertEqual(Word(dictionary: ["spelling": "c", "level": "2"])?.level, 2)
    }

    /// 序列化后再解析应保持一致
    func testWordRoundTrip() {
        let origin = Word(spelling: "benefit", phonetic: "/ˈbenɪfɪt/", meaning: "n. 好处", level: 2)
        let restored = Word(dictionary: origin.toDictionary())
        XCTAssertEqual(restored?.spelling, "benefit")
        XCTAssertEqual(restored?.meaning, "n. 好处")
        XCTAssertEqual(restored?.level, 2)
        XCTAssertEqual(restored?.id, origin.id)
    }

    // MARK: - 二、艾宾浩斯复习计划

    /// 复习阶段按 1 / 2 / 4 / 7 / 15 / 30 天推进
    func testReviewStageAdvance() {
        let word = Word(spelling: "concept", meaning: "n. 概念")
        XCTAssertEqual(word.stage, 0)

        word.advanceReviewStage()
        XCTAssertEqual(word.stage, 1)
        let days = word.nextReviewDate.days(from: Date())
        XCTAssertEqual(days, AppConfig.reviewIntervals[1])

        // 连续推进到最后一阶段后不再越界
        for _ in 0..<10 {
            word.advanceReviewStage()
        }
        XCTAssertEqual(word.stage, AppConfig.reviewIntervals.count - 1)
    }

    /// 答错后复习进度归零并累加错误次数
    func testReviewStageReset() {
        let word = Word(spelling: "adapt", meaning: "v. 适应")
        word.advanceReviewStage()
        word.advanceReviewStage()
        XCTAssertEqual(word.stage, 2)

        word.resetReviewStage(reason: "完全遗忘")
        XCTAssertEqual(word.stage, 0)
        XCTAssertEqual(word.wrongCount, 1)
        XCTAssertEqual(word.wrongReason, "完全遗忘")
        XCTAssertTrue(word.isDue)
    }

    // MARK: - 三、词库筛选与搜索

    private func makeSamples() -> [Word] {
        let list = [
            Word(spelling: "apple", meaning: "n. 苹果", level: 1, category: WordCategory.daily.rawValue),
            Word(spelling: "banana", meaning: "n. 香蕉", level: 2, category: WordCategory.daily.rawValue),
            Word(spelling: "avocado", meaning: "n. 牛油果", level: 3, category: WordCategory.cet6.rawValue)
        ]
        list[1].isMastered = true
        return list
    }

    /// 关键字过滤同时匹配拼写与释义
    func testKeywordFilter() {
        let list = makeSamples()
        let bySpelling = WordStoreFilterHelper.filter(list, keyword: "av")
        XCTAssertEqual(bySpelling.count, 1)
        XCTAssertEqual(bySpelling.first?.spelling, "avocado")

        let byMeaning = WordStoreFilterHelper.filter(list, keyword: "香蕉")
        XCTAssertEqual(byMeaning.count, 1)
        XCTAssertEqual(byMeaning.first?.spelling, "banana")

        let none = WordStoreFilterHelper.filter(list, keyword: "zzz")
        XCTAssertTrue(none.isEmpty)
    }

    /// A-Z 分组与首字母提取
    func testSectionsGrouping() {
        let list = makeSamples()
        let groups = WordStoreFilterHelper.group(list)
        XCTAssertEqual(groups.count, 2)
        XCTAssertEqual(groups[0].letter, "A")
        XCTAssertEqual(groups[0].words.count, 2)
        XCTAssertEqual(groups[1].letter, "B")
    }

    func testFirstLetter() {
        XCTAssertEqual("apple".firstLetter, "A")
        XCTAssertEqual("Zebra".firstLetter, "Z")
        XCTAssertEqual("123".firstLetter, "#")
        XCTAssertEqual("".firstLetter, "#")
    }

    // MARK: - 四、账号体系

    func testPasswordDigestConsistent() {
        let first = User.digest(password: "123456", username: "Tom")
        let second = User.digest(password: "123456", username: "Tom")
        let other = User.digest(password: "123456", username: "Jerry")
        XCTAssertEqual(first, second)
        XCTAssertNotEqual(first, other)
    }

    func testUserVerifyPassword() {
        let user = User(username: "tester", password: "abc123", role: .normal)
        XCTAssertTrue(user.verify(password: "abc123"))
        XCTAssertFalse(user.verify(password: "abc124"))
        XCTAssertFalse(user.isAdmin)
        XCTAssertEqual(user.roleType.title, "普通用户")
    }

    /// 注册校验：密码长度 / 两次输入一致 / 用户名重复
    func testRegisterValidation() {
        // 用 UUID 生成唯一用户名，避免重复运行时与历史数据冲突
        let raw = UUID().uuidString.replacingOccurrences(of: "-", with: "")
        let name = "unit" + (raw as NSString).substring(to: 8)

        let ok = UserStore.shared.register(username: name, password: "123456", confirm: "123456")
        if case .success(let user) = ok {
            XCTAssertEqual(user.username, name)
        } else {
            XCTFail("合法参数应注册成功")
        }

        let mismatch = UserStore.shared.register(username: name + "b", password: "123456", confirm: "654321")
        if case .failure(let message) = mismatch {
            XCTAssertEqual(message, "两次输入的密码不一致")
        } else {
            XCTFail("两次密码不一致时应注册失败")
        }

        let duplicated = UserStore.shared.register(username: name, password: "123456", confirm: "123456")
        if case .failure(let message) = duplicated {
            XCTAssertTrue(message.includes("已被占用"))
        } else {
            XCTFail("重复用户名应注册失败")
        }

        let shortPassword = UserStore.shared.register(username: name + "c", password: "123", confirm: "123")
        if case .failure(let message) = shortPassword {
            XCTAssertEqual(message, "密码至少 6 位")
        } else {
            XCTFail("密码过短应注册失败")
        }
        UserStore.shared.logout()
    }

    // MARK: - 五、联网词典解析

    /// 标准 dictionaryapi.dev 返回结构
    func testParseDictionaryAPIResponse() {
        let raw = "[{\"word\":\"hello\",\"phonetic\":\"həˈləʊ\",\"phonetics\":[{\"text\":\"həˈləʊ\"}],"
            + "\"meanings\":[{\"partOfSpeech\":\"noun\",\"definitions\":[{\"definition\":\"a greeting\",\"example\":\"say hello\"}]}]}]"
        let entry = DictionaryService.parse(data: raw.data(using: .utf8)!)
        XCTAssertNotNil(entry)
        XCTAssertEqual(entry?.word, "hello")
        XCTAssertEqual(entry?.phonetic, "həˈləʊ")
        XCTAssertEqual(entry?.meaning, "a greeting")
        XCTAssertEqual(entry?.example, "say hello")
        XCTAssertEqual(entry?.partOfSpeech, "noun")
    }

    /// 自建服务的精简结构
    func testParseCustomAPIResponse() {
        let raw = "{\"word\":\"world\",\"translation\":\"n. 世界\",\"phonetic\":\"wɜːld\"}"
        let entry = DictionaryService.parse(data: raw.data(using: .utf8)!)
        XCTAssertEqual(entry?.meaning, "n. 世界")
        XCTAssertEqual(entry?.phonetic, "wɜːld")
    }

    /// 字段缺失 / 非法 JSON 一律返回 nil，不崩溃
    func testParseInvalidResponse() {
        XCTAssertNil(DictionaryService.parse(data: "not a json".data(using: .utf8)!))
        XCTAssertNil(DictionaryService.parse(data: "[]".data(using: .utf8)!))
        let partial = "{\"word\":\"hi\"}".data(using: .utf8)!
        let entry = DictionaryService.parse(data: partial)
        XCTAssertEqual(entry?.word, "hi")
        XCTAssertEqual(entry?.meaning, "暂无释义")
    }

    // MARK: - 六、本地存储

    func testStorageWriteAndRead() {
        let payload: [[String: Any]] = [["spelling": "storage", "meaning": "n. 存储"]]
        XCTAssertTrue(Storage.ensureDirectory())
        XCTAssertTrue(Storage.writeArray(payload, fileName: "unit_test.json"))
        let readBack = Storage.readArray(fileName: "unit_test.json")
        XCTAssertEqual(readBack.count, 1)
        XCTAssertEqual(readBack.first?["spelling"] as? String, "storage")
    }

    /// 文件不存在时返回空数组而不是崩溃
    func testStorageMissingFile() {
        let result = Storage.readArray(fileName: "not_exist_12345.json")
        XCTAssertTrue(result.isEmpty)
    }

    // MARK: - 七、学习统计

    func testStudyTrendLength() {
        let trend = StudyStore.shared.trend(days: 7)
        XCTAssertEqual(trend.count, 7)
        // 最后一项是今天
        XCTAssertEqual(trend.last?.day, Date().dayKey)
    }

    func testCheckInIdempotent() {
        _ = StudyStore.shared.checkIn()
        XCTAssertFalse(StudyStore.shared.checkIn(), "同一天重复打卡应返回 false")
    }
}

// MARK: - 测试辅助

/// 把 WordStore 的筛选逻辑抽出来做纯函数测试，避免污染真实词库
enum WordStoreFilterHelper {

    static func filter(_ words: [Word], keyword: String) -> [Word] {
        let trimmed = keyword.trimmed().lowercased()
        if trimmed.isEmpty { return words }
        return words.filter {
            $0.spelling.lowercased().includes(trimmed)
                || $0.meaning.lowercased().includes(trimmed)
                || $0.phonetic.lowercased().includes(trimmed)
        }
    }

    static func group(_ words: [Word]) -> [WordSection] {
        var buckets: [String: [Word]] = [:]
        for word in words {
            var bucket = buckets[word.spelling.firstLetter] ?? []
            bucket.append(word)
            buckets[word.spelling.firstLetter] = bucket
        }
        let letters = buckets.keys.sorted()
        return letters.map { WordSection(letter: $0, words: buckets[$0] ?? []) }
    }
}
