//
//  Storage.swift
//  随身记单词
//
//  本地存储统一入口：所有 JSON 文件都位于沙盒 Documents/WordPocket/ 下，
//  读写失败不会 crash，只记录错误并返回空数据，保证断网 / 磁盘异常时 App 仍可用。
//

import Foundation

struct Storage {

    /// Documents/WordPocket
    static var rootDirectory: URL {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent(AppConfig.storageDirectory, isDirectory: true)
    }

    static func url(for fileName: String) -> URL {
        return rootDirectory.appendingPathComponent(fileName)
    }

    /// 确保目录存在（首次启动调用）
    @discardableResult
    static func ensureDirectory() -> Bool {
        let manager = FileManager.default
        var isDirectory: ObjCBool = false
        if manager.fileExists(atPath: rootDirectory.path, isDirectory: &isDirectory) {
            return isDirectory.boolValue
        }
        do {
            try manager.createDirectory(at: rootDirectory, withIntermediateDirectories: true, attributes: nil)
            return true
        } catch {
            print("[Storage] 创建目录失败: \(error)")
            return false
        }
    }

    /// 读取 JSON 数组；文件不存在或格式非法时返回空数组
    static func readArray(fileName: String) -> [[String: Any]] {
        let fileURL = url(for: fileName)
        guard FileManager.default.fileExists(atPath: fileURL.path) else { return [] }
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        guard let object = try? JSONSerialization.jsonObject(with: data, options: []),
            let array = object as? [[String: Any]] else {
            print("[Storage] \(fileName) 解析失败，已忽略")
            return []
        }
        return array
    }

    /// 写入 JSON 数组（原子写，避免中途被杀导致文件损坏）
    static func writeArray(_ array: [[String: Any]], fileName: String) -> Bool {
        ensureDirectory()
        do {
            let data = try JSONSerialization.data(withJSONObject: array, options: .prettyPrinted)
            try data.write(to: url(for: fileName), options: .atomic)
            return true
        } catch {
            print("[Storage] 写入 \(fileName) 失败: \(error)")
            return false
        }
    }

    /// 读取任意 JSON 对象（导入备份时使用）
    static func readJSONObject(from url: URL) -> Any? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: [])
    }

    /// 文件大小描述
    static func sizeDescription(of fileName: String) -> String {
        let fileURL = url(for: fileName)
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: fileURL.path),
            let size = attributes[.size] as? NSNumber else {
            return "0 KB"
        }
        let kilobytes = size.doubleValue / 1024.0
        if kilobytes < 1024 {
            return String(format: "%.1f KB", kilobytes)
        }
        return String(format: "%.2f MB", kilobytes / 1024.0)
    }
}
