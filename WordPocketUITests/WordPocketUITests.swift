//
//  WordPocketUITests.swift
//  随身记单词 - 界面自动化测试（XCUITest）
//
//  每个用例都带 -uitest-reset 启动，清空本地数据后从种子词库开始，互不影响。
//  关键步骤会截图并保存到测试结果（xcresult）里，可用于测试报告。
//

import XCTest

class WordPocketUITests: XCTestCase {

    var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-uitest-reset"]
    }

    // MARK: - 工具方法

    func shot(_ name: String) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func waitFor(_ element: XCUIElement, _ timeout: TimeInterval = 8, file: StaticString = #file, line: UInt = #line) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "等待超时：\(element)", file: file, line: line)
    }

    func type(_ field: XCUIElement, _ text: String) {
        field.tap()
        field.typeText(text)
    }

    /// 关闭标题为 title 的弹窗（点「好的」）
    func closeAlert(_ title: String, button: String = "好的") {
        let alert = app.alerts[title]
        waitFor(alert)
        shot("弹窗-\(title)")
        alert.buttons[button].tap()
    }

    func login(_ user: String = "admin", _ password: String = "admin123") {
        waitFor(app.buttons["登 录"])
        type(app.textFields.element(boundBy: 0), user)
        type(app.secureTextFields.element(boundBy: 0), password)
        app.buttons["登 录"].tap()
        closeAlert("登录成功")
        waitFor(app.tabBars.buttons["今日学习"])
    }

    // MARK: - 1. 用户管理

    func testLoginFailureThenAdminLogin() {
        app.launch()
        waitFor(app.buttons["登 录"])
        shot("登录页")

        app.buttons["登 录"].tap()
        closeAlert("登录失败")                       // 空用户名

        type(app.textFields.element(boundBy: 0), "admin")
        type(app.secureTextFields.element(boundBy: 0), "wrong-pass")
        app.buttons["登 录"].tap()
        closeAlert("登录失败")                       // 密码错误

        app.terminate()

        // 重新启动后用正确密码登录
        app.launch()
        login()
        XCTAssertEqual(app.tabBars.buttons.count, 3)
        shot("主界面-三个Tab")
    }

    func testRegisterValidationAndLogout() {
        app.launch()
        waitFor(app.buttons["注册新账号"])
        app.buttons["注册新账号"].tap()
        waitFor(app.navigationBars["注册账号"])
        shot("注册页")

        type(app.textFields.element(boundBy: 0), "tester01")
        type(app.secureTextFields.element(boundBy: 0), "123456")
        type(app.secureTextFields.element(boundBy: 1), "654321")
        app.buttons["注册并登录"].tap()
        closeAlert("注册失败")                       // 两次密码不一致

        let confirm = app.secureTextFields.element(boundBy: 1)
        confirm.tap()
        for _ in 0..<6 { confirm.typeText(XCUIKeyboardKey.delete.rawValue) }
        confirm.typeText("123456")
        app.buttons["注册并登录"].tap()
        closeAlert("注册成功")
        waitFor(app.tabBars.buttons["我的"])

        app.tabBars.buttons["我的"].tap()
        waitFor(app.buttons["退出登录"])
        shot("我的-普通用户")
        app.buttons["退出登录"].tap()
        let alert = app.alerts["退出登录"]
        waitFor(alert)
        alert.buttons["确定"].tap()
        waitFor(app.buttons["登 录"])
    }

    func testForgotPassword() {
        app.launch()
        waitFor(app.buttons["忘记密码？"])
        app.buttons["忘记密码？"].tap()
        waitFor(app.navigationBars["找回密码"])
        type(app.textFields.element(boundBy: 0), "admin")
        type(app.secureTextFields.element(boundBy: 0), "newpass1")
        type(app.secureTextFields.element(boundBy: 1), "newpass1")
        shot("找回密码")
        app.buttons["重置密码"].tap()
        closeAlert("重置成功")
        login("admin", "newpass1")
    }

    // MARK: - 2. 动态表视图 / 搜索 / 分段 / 树形导航

    func testWordListSearchFilterAndDetail() {
        app.launch()
        login()
        app.tabBars.buttons["全部词库"].tap()
        waitFor(app.navigationBars["全部词库"])
        waitFor(app.staticTexts["abandon"])
        shot("全部词库")

        let search = app.searchFields.element(boundBy: 0)
        search.tap()
        search.typeText("aban")
        waitFor(app.staticTexts["abandon"])
        XCTAssertFalse(app.staticTexts["benefit"].exists, "搜索后不相关的词应被过滤")
        shot("搜索-aban")
        // 清空搜索词
        search.buttons.element(boundBy: 0).tap()
        if app.buttons["Cancel"].exists { app.buttons["Cancel"].tap() }

        app.segmentedControls.buttons["已掌握"].tap()
        shot("筛选-已掌握")
        waitFor(app.staticTexts["ability"])          // 种子数据中 1 星词默认已掌握
        XCTAssertFalse(app.staticTexts["abandon"].exists)

        app.segmentedControls.buttons["待复习"].tap()
        waitFor(app.staticTexts["abandon"])
        shot("筛选-待复习")

        app.segmentedControls.buttons["全部"].tap()
        app.staticTexts["abandon"].tap()
        waitFor(app.navigationBars["单词详情"])
        shot("单词详情")
        app.buttons["标记为已掌握"].tap()
        waitFor(app.buttons["取消已掌握"])
        app.navigationBars["单词详情"].buttons.element(boundBy: 0).tap()
        waitFor(app.navigationBars["全部词库"])
    }

    func testAddWordModalAndDuplicate() {
        app.launch()
        login()
        app.tabBars.buttons["全部词库"].tap()
        waitFor(app.navigationBars["全部词库"])
        app.navigationBars["全部词库"].buttons.element(boundBy: app.navigationBars["全部词库"].buttons.count - 1).tap()
        waitFor(app.navigationBars["添加单词"])
        shot("添加单词-模态")

        app.buttons["保存到词库"].tap()
        closeAlert("无法保存")                       // 拼写为空

        type(app.textFields.element(boundBy: 0), "zephyr")
        type(app.textFields.element(boundBy: 2), "n. 和风\n")   // 回车收起键盘
        app.buttons["保存到词库"].tap()
        waitFor(app.navigationBars["全部词库"])
        let search = app.searchFields.element(boundBy: 0)
        search.tap()
        search.typeText("zephyr")
        waitFor(app.staticTexts["zephyr"])
        shot("新增单词出现在列表")

        // 重复添加
        app.navigationBars["全部词库"].buttons.element(boundBy: app.navigationBars["全部词库"].buttons.count - 1).tap()
        waitFor(app.navigationBars["添加单词"])
        type(app.textFields.element(boundBy: 0), "abandon")
        type(app.textFields.element(boundBy: 2), "v. 放弃\n")
        app.buttons["保存到词库"].tap()
        closeAlert("重复添加")
        app.navigationBars["添加单词"].buttons["取消"].tap()
        waitFor(app.navigationBars["全部词库"])
    }

    func testSwipeToDelete() {
        app.launch()
        login()
        app.tabBars.buttons["全部词库"].tap()
        let cell = app.staticTexts["absorb"]
        waitFor(cell)
        cell.swipeLeft()
        let delete = app.buttons["删除"]
        waitFor(delete)
        shot("左滑删除")
        delete.tap()
        let gone = NSPredicate(format: "exists == false")
        expectation(for: gone, evaluatedWith: app.staticTexts["absorb"], handler: nil)
        waitForExpectations(timeout: 5, handler: nil)
    }

    func testScrollWith300PlusWords() {
        app.launchArguments = ["-uitest-reset", "-uitest-stress"]
        app.launch()
        login()
        app.tabBars.buttons["全部词库"].tap()
        let table = app.tables.element(boundBy: 0)
        waitFor(table)
        let start = Date()
        // CI 模拟器较慢时，快速滑动偶尔会被识别成点击而进入详情页；遇到就先返回再继续滑
        func backToListIfNeeded() {
            let detail = app.navigationBars["单词详情"]
            if detail.exists { detail.buttons.element(boundBy: 0).tap() }
            waitFor(app.navigationBars["全部词库"])
        }
        for _ in 0..<8 { backToListIfNeeded(); app.tables.element(boundBy: 0).swipeUp(velocity: .fast) }
        for _ in 0..<8 { backToListIfNeeded(); app.tables.element(boundBy: 0).swipeDown(velocity: .fast) }
        backToListIfNeeded()
        let elapsed = Date().timeIntervalSince(start)
        shot("324条词库滚动后")
        print("UITEST_SCROLL 16 次快速滑动耗时 \(elapsed) 秒")
        XCTAssertTrue(app.staticTexts["abandon"].waitForExistence(timeout: 5))
    }

    // MARK: - 3. 今日学习 / 卡片翻转 / 滑块 / 打卡模态

    func testTodayStudyFlowAndCheckIn() {
        app.launch()
        login()
        waitFor(app.buttons["显示释义"])
        shot("今日学习-正面")
        app.buttons["显示释义"].tap()
        waitFor(app.buttons["返回单词"])
        shot("今日学习-翻面")

        app.buttons["认识了，下一个"].tap()
        app.buttons["不认识，加入错题本"].tap()
        let sheet = app.sheets["这个词怎么没记住？"]
        waitFor(sheet)
        shot("错题原因")
        sheet.buttons["完全遗忘"].tap()
        app.buttons["跳过这个词"].tap()

        // 每日目标拉到最小 5 个，剩下的词快速学完
        let slider = app.sliders.element(boundBy: 0)
        if slider.exists {
            slider.adjust(toNormalizedSliderPosition: 0)
            shot("每日目标-滑块")
        }
        var guardCount = 0
        while app.buttons["认识了，下一个"].exists && app.buttons["认识了，下一个"].isHittable && guardCount < 30 {
            app.buttons["认识了，下一个"].tap()
            guardCount += 1
        }
        waitFor(app.buttons["完成打卡"])
        shot("今日任务完成")
        app.buttons["完成打卡"].tap()
        waitFor(app.buttons["确认打卡"])
        shot("打卡-模态")
        app.buttons["确认打卡"].tap()
        let done = app.buttons["打卡成功 ✓"]
        _ = done.waitForExistence(timeout: 3)
        shot("打卡成功")
    }

    // MARK: - 4. 我的 / 静态表视图 / 统计 / 错题本 / 关于

    func testMineSettingsStatsWrongBookAbout() {
        app.launch()
        login()
        app.tabBars.buttons["我的"].tap()
        waitFor(app.buttons["我的设置"])
        shot("我的")

        app.buttons["我的设置"].tap()
        waitFor(app.navigationBars["我的设置"])
        waitFor(app.staticTexts["每日学习目标"])
        XCTAssertTrue(app.staticTexts["导出词库 JSON 备份"].exists)
        shot("设置-静态表视图")
        app.sliders.element(boundBy: 0).adjust(toNormalizedSliderPosition: 0.5)
        app.swipeUp()
        waitFor(app.staticTexts["关于随身记单词"])
        shot("设置-系统信息")
        app.staticTexts["关于随身记单词"].tap()
        waitFor(app.navigationBars["关于"])
        shot("关于")
        app.navigationBars["关于"].buttons.element(boundBy: 0).tap()
        app.navigationBars["我的设置"].buttons.element(boundBy: 0).tap()

        app.buttons["学习统计与 7 天趋势"].tap()
        waitFor(app.navigationBars["学习统计"])
        shot("学习统计")
        app.navigationBars["学习统计"].buttons.element(boundBy: 0).tap()

        app.buttons["错题本"].tap()
        waitFor(app.navigationBars["错题本"])
        shot("错题本")
        app.navigationBars["错题本"].buttons.element(boundBy: 0).tap()
    }

    func testExportShareSheet() {
        app.launch()
        login()
        app.tabBars.buttons["我的"].tap()
        app.buttons["我的设置"].tap()
        waitFor(app.staticTexts["导出词库 JSON 备份"])
        app.staticTexts["导出词库 JSON 备份"].tap()
        sleep(2)
        shot("导出-分享面板")
        XCTAssertTrue(app.state == .runningForeground, "导出后 App 不应崩溃")
    }
}
