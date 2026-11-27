//
//  WordStore.swift
//  随身记单词
//
//  词库仓库（单例）：
//  - 负责单词的增删改查、筛选、A-Z 分组、JSON 导入导出
//  - 所有变更立即落盘，保证断网与杀进程后数据不丢
//  - 列表页只依赖仓库，不直接操作文件，符合 MVC 的分层约定
//

import Foundation

/// 词库分区（A-Z 分组用）
struct WordSection {
    var letter: String
    var words: [Word]
}

final class WordStore {

    static let shared = WordStore()

    private(set) var words: [Word] = []
    private var isDirty = false

    private init() {
        load()
    }

    // MARK: - 读写

    private func load() {
        let raw = Storage.readArray(fileName: AppConfig.wordsFileName)
        words = raw.flatMap { Word(dictionary: $0) }
        words.sort { $0.spelling.lowercased() < $1.spelling.lowercased() }
    }

    /// 首次启动写入种子词库
    func bootstrapIfNeeded() {
        Storage.ensureDirectory()
        let fileURL = Storage.url(for: AppConfig.wordsFileName)
        guard !FileManager.default.fileExists(atPath: fileURL.path) else {
            if words.isEmpty { load() }
            return
        }
        words = WordStore.seedWords()
        save()
    }

    /// 立即落盘
    func flush() {
        guard isDirty else { return }
        save()
    }

    private func save() {
        let success = Storage.writeArray(words.map { $0.toDictionary() }, fileName: AppConfig.wordsFileName)
        if success { isDirty = false }
    }

    private func markDirty() {
        isDirty = true
        save()
    }

    // MARK: - 查询

    var count: Int {
        return words.count
    }

    var masteredCount: Int {
        return words.filter { $0.isMastered }.count
    }

    var dueCount: Int {
        return words.filter { $0.isDue }.count
    }

    var wrongCount: Int {
        return words.filter { !$0.wrongReason.isEmpty }.count
    }

    func word(with id: String) -> Word? {
        return words.first { $0.id == id }
    }

    func contains(spelling: String) -> Bool {
        let target = spelling.trimmed().lowercased()
        return words.contains { $0.spelling.lowercased() == target }
    }

    /// 按筛选条件 + 搜索关键字取词
    func filteredWords(filter: WordFilter, keyword: String) -> [Word] {
        let trimmed = keyword.trimmed().lowercased()
        return words.filter { word in
            // 1. 分类筛选
            switch filter {
            case .all:
                break
            case .due:
                if !word.isDue { return false }
            case .mastered:
                if !word.isMastered { return false }
            }
            // 2. 关键字（拼写 / 释义 / 音标）
            if trimmed.isEmpty { return true }
            return word.spelling.lowercased().includes(trimmed)
                || word.meaning.lowercased().includes(trimmed)
                || word.phonetic.lowercased().includes(trimmed)
        }
    }

    /// A-Z 分组，用于分节表视图与右侧索引
    func sections(filter: WordFilter, keyword: String) -> [WordSection] {
        let list = filteredWords(filter: filter, keyword: keyword)
        var buckets: [String: [Word]] = [:]
        for word in list {
            let letter = word.spelling.firstLetter
            // Swift 3 无 Dictionary(default:) 下标，用取出-追加-写回的写法
            var bucket = buckets[letter] ?? []
            bucket.append(word)
            buckets[letter] = bucket
        }
        let letters = buckets.keys.sorted { lhs, rhs in
            // "#" 永远排在最后
            if lhs == "#" { return false }
            if rhs == "#" { return true }
            return lhs < rhs
        }
        return letters.map { letter in
            WordSection(letter: letter,
                        words: (buckets[letter] ?? []).sorted {
                            $0.spelling.lowercased() < $1.spelling.lowercased()
                        })
        }
    }

    /// 待复习单词（按下次复习时间升序）
    func dueWords() -> [Word] {
        return words.filter { $0.isDue }.sorted { $0.nextReview < $1.nextReview }
    }

    /// 错题本列表
    func wrongWords() -> [Word] {
        return words.filter { !$0.wrongReason.isEmpty }
            .sorted { $0.wrongCount > $1.wrongCount }
    }

    // MARK: - 增删改

    /// 新增单词；返回 false 表示拼写重复
    @discardableResult
    func add(_ word: Word) -> Bool {
        guard !contains(spelling: word.spelling) else { return false }
        words.append(word)
        sortAndSave()
        return true
    }

    /// 批量导入（跳过重复与非法数据）
    func add(contentsOf list: [Word]) -> (added: Int, skipped: Int) {
        var added = 0
        var skipped = 0
        for word in list {
            if contains(spelling: word.spelling) {
                skipped += 1
                continue
            }
            words.append(word)
            added += 1
        }
        sortAndSave()
        return (added, skipped)
    }

    func update(_ word: Word) {
        #if swift(>=4.2)
        let found = words.firstIndex(where: { $0.id == word.id })
        #else
        let found = words.index(where: { $0.id == word.id })
        #endif
        if let index = found {
            words[index] = word
            sortAndSave()
        }
    }

    func remove(word: Word) {
        words = words.filter { $0.id != word.id }
        markDirty()
    }

    func remove(at index: Int) {
        guard index >= 0 && index < words.count else { return }
        words.remove(at: index)
        markDirty()
    }

    func removeAll() {
        words.removeAll()
        markDirty()
    }

    /// 标记掌握 / 取消掌握
    func toggleMastered(_ word: Word) {
        word.isMastered = !word.isMastered
        if word.isMastered {
            word.nextReview = Date().addingTimeInterval(TimeInterval(AppConfig.reviewIntervals.last! * 86400)).timeIntervalSince1970
            word.wrongReason = ""
        } else {
            word.stage = 0
            word.nextReview = Date().timeIntervalSince1970
        }
        markDirty()
    }

    /// 批量生成测试数据，用于验证 200 条以上数据量的滚动性能
    func generateStressTestWords(count: Int) {
        let samples = WordStore.seedWords()
        var generated: [Word] = []
        for index in 0..<count {
            let base = samples[index % samples.count]
            let word = Word(spelling: "\(base.spelling)\(index)",
                phonetic: base.phonetic,
                meaning: base.meaning,
                example: base.example,
                level: base.level,
                category: base.category)
            generated.append(word)
        }
        _ = add(contentsOf: generated)
    }

    private func sortAndSave() {
        words.sort { $0.spelling.lowercased() < $1.spelling.lowercased() }
        markDirty()
    }

    // MARK: - 导入导出

    /// 导出为 JSON 文件，返回文件地址
    func exportJSON() -> URL? {
        let fileName = "wordbook_backup_\(Date().dayKey).json"
        let fileURL = Storage.url(for: fileName)
        do {
            let array = words.map { $0.toDictionary() }
            let data = try JSONSerialization.data(withJSONObject: array, options: .prettyPrinted)
            try data.write(to: fileURL, options: .atomic)
            return fileURL
        } catch {
            print("[WordStore] 导出失败: \(error)")
            return nil
        }
    }

    /// 从 JSON 文件导入，返回 (成功数, 跳过数)
    func importJSON(from url: URL) throws -> (added: Int, skipped: Int) {
        guard let object = Storage.readJSONObject(from: url) else {
            throw ImportError.invalidJSON
        }
        guard let array = object as? [[String: Any]] else {
            throw ImportError.invalidFormat
        }
        let parsed = array.flatMap { Word(dictionary: $0) }
        guard !parsed.isEmpty else {
            throw ImportError.emptyData
        }
        return add(contentsOf: parsed)
    }

    enum ImportError: Error {
        case invalidJSON
        case invalidFormat
        case emptyData

        var message: String {
            switch self {
            case .invalidJSON:   return "文件不是合法的 JSON，请检查后重试"
            case .invalidFormat: return "JSON 顶层必须是单词数组"
            case .emptyData:     return "没有解析到有效单词，请检查字段 spelling / meaning"
            }
        }
    }

    // MARK: - 种子数据

    /// 内置词库：24 个常用词，覆盖四个分类与三档难度
    static func seedWords() -> [Word] {
        let raw: [(String, String, String, String, Int, WordCategory)] = [
            ("abandon", "/əˈbændən/", "v. 放弃；抛弃", "He abandoned the plan at last.", 2, .cet4),
            ("ability", "/əˈbɪləti/", "n. 能力；才能", "She has the ability to solve it.", 1, .cet4),
            ("absorb", "/əbˈzɔːrb/", "v. 吸收；吸引", "Plants absorb water from the soil.", 2, .cet4),
            ("accurate", "/ˈækjərət/", "adj. 精确的；准确的", "We need accurate data.", 2, .cet6),
            ("achieve", "/əˈtʃiːv/", "v. 达到；完成", "You can achieve your goal.", 1, .cet4),
            ("adapt", "/əˈdæpt/", "v. 适应；改编", "He adapted to the new school.", 2, .cet6),
            ("adequate", "/ˈædɪkwət/", "adj. 足够的；适当的", "The room is adequate for two.", 3, .cet6),
            ("advocate", "/ˈædvəkeɪt/", "v. 提倡 n. 拥护者", "They advocate a healthy diet.", 3, .cet6),
            ("aesthetic", "/esˈθetɪk/", "adj. 美学的；审美的", "The design has aesthetic value.", 3, .ielts),
            ("ambiguous", "/æmˈbɪɡjuəs/", "adj. 模棱两可的", "His answer was ambiguous.", 3, .ielts),
            ("benefit", "/ˈbenɪfɪt/", "n. 好处 v. 有益于", "Exercise benefits your health.", 1, .cet4),
            ("brilliant", "/ˈbrɪliənt/", "adj. 出色的；明亮的", "What a brilliant idea!", 2, .cet6),
            ("campaign", "/kæmˈpeɪn/", "n. 运动；战役", "They started a reading campaign.", 2, .cet6),
            ("coherent", "/koʊˈhɪrənt/", "adj. 连贯的；条理清楚的", "She gave a coherent speech.", 3, .ielts),
            ("coffee", "/ˈkɔːfi/", "n. 咖啡", "I drink coffee every morning.", 1, .daily),
            ("colleague", "/ˈkɑːliːɡ/", "n. 同事", "My colleague helps me a lot.", 2, .daily),
            ("commit", "/kəˈmɪt/", "v. 承诺；犯（错误）", "He committed to the project.", 2, .cet6),
            ("concept", "/ˈkɑːnsept/", "n. 概念；观念", "The concept is easy to understand.", 2, .cet4),
            ("confident", "/ˈkɑːnfɪdənt/", "adj. 自信的", "Be confident in yourself.", 1, .cet4),
            ("delicious", "/dɪˈlɪʃəs/", "adj. 美味的", "The soup smells delicious.", 1, .daily),
            ("diligent", "/ˈdɪlɪdʒənt/", "adj. 勤奋的", "She is a diligent student.", 2, .cet6),
            ("efficient", "/ɪˈfɪʃnt/", "adj. 高效的", "This method is more efficient.", 2, .cet6),
            ("embrace", "/ɪmˈbreɪs/", "v. 拥抱；欣然接受", "Embrace the change.", 2, .ielts),
            ("fluent", "/ˈfluːənt/", "adj. 流利的", "He is fluent in English.", 2, .daily)
        ]
        return raw.map { item in
            let word = Word(spelling: item.0,
                            phonetic: item.1,
                            meaning: item.2,
                            example: item.3,
                            level: item.4,
                            category: item.5.rawValue)
            // 种子数据预置不同的复习阶段，方便演示「待复习」筛选
            if item.4 == 1 {
                word.isMastered = true
            }
            return word
        }
    }
}
