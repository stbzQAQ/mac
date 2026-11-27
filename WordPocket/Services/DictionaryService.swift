//
//  DictionaryService.swift
//  随身记单词
//
//  联网词典服务：
//  - 使用原生 URLSession，自定义 delegate 实现 NSURLSessionDataDelegate，
//    在 URLSession 回调中增量接收数据，而不是只用 dataTask 闭包；
//  - 统一处理「正常 / 弱网等待 / 断网」三种状态；
//  - 页面退出时调用 cancel()，避免请求回调持有已销毁控制器造成内存泄漏。
//

import Foundation

/// 词典查询结果
struct DictionaryEntry {
    var word: String
    var phonetic: String
    var meaning: String
    var example: String
    var partOfSpeech: String

    init(word: String, phonetic: String, meaning: String, example: String, partOfSpeech: String) {
        self.word = word
        self.phonetic = phonetic
        self.meaning = meaning
        self.example = example
        self.partOfSpeech = partOfSpeech
    }
}

enum DictionaryError: Error, Equatable {
    case noNetwork
    case notFound
    case invalidResponse
    case cancelled

    var message: String {
        switch self {
        case .noNetwork:       return "当前无网络连接，已切换为手动添加模式"
        case .notFound:        return "词典中未收录该单词，可手动补充释义"
        case .invalidResponse: return "服务器返回数据异常，请稍后重试"
        case .cancelled:       return "请求已取消"
        }
    }
}

enum DictionaryResult {
    case success(DictionaryEntry)
    case failure(DictionaryError)
}

final class DictionaryService: NSObject, URLSessionDataDelegate {

    static let shared = DictionaryService()

    private var session: URLSession!
    private var task: URLSessionDataTask?
    private var buffer = Data()
    private var completion: ((DictionaryResult) -> Void)?
    private var statusCode = 0

    private override init() {
        super.init()
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = AppConfig.requestTimeout
        configuration.timeoutIntervalForResource = AppConfig.requestTimeout * 2
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        // 回调放到主队列：completion 里会直接刷新 UIKit 控件（指示器、输入框、弹窗），
        // 必须在主线程执行；同时让 task / buffer / completion 只在主线程读写，避免数据竞争。
        session = URLSession(configuration: configuration, delegate: self, delegateQueue: OperationQueue.main)
    }

    deinit {
        session.invalidateAndCancel()
    }

    // MARK: - 对外接口

    var isLoading: Bool {
        return task != nil
    }

    /// 查询单词。同一时间只允许一个请求，重复调用会取消上一个。
    func lookup(word: String, completion: @escaping (DictionaryResult) -> Void) {
        let keyword = word.trimmed()
        guard !keyword.isEmpty else {
            completion(.failure(.notFound))
            return
        }
        cancel()

        guard let encoded = keyword.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
            let url = URL(string: AppConfig.dictionaryAPI + encoded) else {
            completion(.failure(.invalidResponse))
            return
        }

        self.completion = completion
        buffer = Data()
        statusCode = 0

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = AppConfig.requestTimeout

        let dataTask = session.dataTask(with: request)
        task = dataTask
        dataTask.resume()
    }

    /// 取消请求（页面 deinit 或用户主动返回时调用）
    func cancel() {
        task?.cancel()
        task = nil
        completion = nil
        buffer = Data()
    }

    // MARK: - URLSessionDataDelegate

    func urlSession(_ session: URLSession,
                    dataTask: URLSessionDataTask,
                    didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        guard dataTask === self.task else {
            completionHandler(.cancel)
            return
        }
        if let http = response as? HTTPURLResponse {
            statusCode = http.statusCode
        }
        completionHandler(.allow)
    }

    func urlSession(_ session: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        // 只接收当前任务的数据，已被取消的旧任务残留回调直接忽略
        guard dataTask === self.task else { return }
        buffer.append(data)
    }

    func urlSession(_ session: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        // 旧任务（已被 cancel() 或新请求替换）的结束回调不能消费新请求的 completion
        guard task === self.task else { return }
        // 请求结束，先清空任务引用，避免循环引用与重复回调
        let callback = completion
        completion = nil
        self.task = nil

        guard let callback = callback else { return }

        if let error = error as NSError? {
            if error.code == NSURLErrorCancelled {
                callback(.failure(.cancelled))
            } else if error.code == NSURLErrorNotConnectedToInternet
                || error.code == NSURLErrorCannotFindHost
                || error.code == NSURLErrorCannotConnectToHost
                || error.code == NSURLErrorNetworkConnectionLost
                || error.code == NSURLErrorTimedOut {
                callback(.failure(.noNetwork))
            } else {
                callback(.failure(.invalidResponse))
            }
            return
        }

        if statusCode == 404 {
            callback(.failure(.notFound))
            return
        }
        guard statusCode == 200 else {
            callback(.failure(.invalidResponse))
            return
        }
        guard let entry = DictionaryService.parse(data: buffer) else {
            callback(.failure(.invalidResponse))
            return
        }
        callback(.success(entry))
    }

    // MARK: - 解析（同时供单元测试调用）

    /// 兼容多种词典返回结构：
    /// 1) dictionaryapi.dev：顶层数组 + phonetics / meanings
    /// 2) 自建服务：{"word":"","phonetic":"","translation":""}
    /// 字段缺失时回退空串，绝不因缺字段崩溃。
    static func parse(data: Data) -> DictionaryEntry? {
        guard let object = try? JSONSerialization.jsonObject(with: data, options: []) else {
            return nil
        }

        if let array = object as? [[String: Any]], let first = array.first {
            return parseEntry(dictionary: first)
        }
        if let dictionary = object as? [String: Any] {
            if let data = dictionary["data"] as? [String: Any] {
                return parseEntry(dictionary: data)
            }
            return parseEntry(dictionary: dictionary)
        }
        return nil
    }

    private static func parseEntry(dictionary: [String: Any]) -> DictionaryEntry? {
        let word = (dictionary["word"] as? String) ?? ""
        var phonetic = (dictionary["phonetic"] as? String) ?? (dictionary["phoneticText"] as? String) ?? ""

        if phonetic.isEmpty, let phonetics = dictionary["phonetics"] as? [[String: Any]] {
            for item in phonetics {
                if let text = item["text"] as? String, !text.isEmpty {
                    phonetic = text
                    break
                }
            }
        }

        // 中文释义优先（自建服务 / 中文词典）
        if let translation = dictionary["translation"] as? String, !translation.isEmpty {
            let example = (dictionary["example"] as? String) ?? ""
            return DictionaryEntry(word: word,
                                   phonetic: phonetic,
                                   meaning: translation,
                                   example: example,
                                   partOfSpeech: (dictionary["partOfSpeech"] as? String) ?? "")
        }

        var meaning = ""
        var example = ""
        var partOfSpeech = ""
        if let meanings = dictionary["meanings"] as? [[String: Any]], let firstMeaning = meanings.first {
            partOfSpeech = (firstMeaning["partOfSpeech"] as? String) ?? ""
            if let definitions = firstMeaning["definitions"] as? [[String: Any]], let first = definitions.first {
                meaning = (first["definition"] as? String) ?? ""
                example = (first["example"] as? String) ?? ""
            }
        }
        if meaning.isEmpty {
            meaning = (dictionary["meaning"] as? String) ?? ""
        }
        if meaning.isEmpty && word.isEmpty {
            return nil
        }
        return DictionaryEntry(word: word.isEmpty ? "" : word,
                               phonetic: phonetic,
                               meaning: meaning.isEmpty ? "暂无释义" : meaning,
                               example: example,
                               partOfSpeech: partOfSpeech)
    }
}
