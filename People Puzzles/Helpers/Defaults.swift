//
//  Defaults.swift
//  People Puzzles
//
//  Created by Emmanuel Gyekye Atta-Penkra on 2/1/24.
//

import Foundation
import UIKit
import CoreHaptics
import AudioToolbox
import AVFoundation

class Defaults {
    class General {
        static func haptics(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
            UIImpactFeedbackGenerator(style: style).impactOccurred()
//            UINotificationFeedbackGenerator().notificationOccurred(.success)
//            let generator = UINotificationFeedbackGenerator()
//            generator.prepare()
//            generator.notificationOccurred(.success)
//            AudioServicesPlaySystemSound(1519)
        }
        
        static var currentViewController: UIViewController? {
            return UIApplication.shared.windows.first?.rootViewController
        }
        
        static func showAlert(title: String? = nil, messsage: String? = nil, items: [String] = [], style: UIAlertController.Style = .alert, destructive: String? = nil, destructiveAction: ((UIAlertAction) -> ())? = nil, callback: ((Int) -> Void)? = nil){
            let alertController = UIAlertController(title: title, message: messsage, preferredStyle: style)
            alertController.overrideUserInterfaceStyle = .dark
            
            for i in 0 ..< items.count {
                alertController.addAction(UIAlertAction(title: items[i], style: .default, handler: { _ in
                    callback?(i)
                }))
            }
            
//            if showCancel && callback != nil {
            if style == .actionSheet {
                alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            }
            
            if let destructive {
                alertController.addAction(UIAlertAction(title: destructive, style: .destructive, handler: destructiveAction))
            }
            
            currentViewController?.present(alertController, animated: true)
        }
        
        static func showAlertDialog(title: String? = nil, messsage: String? = nil, placeholder: String = "", text: String? = nil, keyboardType: UIKeyboardType = .default, textAlignment: NSTextAlignment = .center, capitalization: UITextAutocapitalizationType = .sentences, callback: @escaping (String) -> ()){
            let alertController = UIAlertController(title: title, message: messsage, preferredStyle: .alert)
                    
            alertController.addTextField { (textField) in
                textField.textAlignment = textAlignment
                textField.placeholder = placeholder
                textField.text = text
                textField.font = .systemFont(ofSize: 18)
                textField.autocapitalizationType = capitalization
                textField.keyboardType = keyboardType
            }

            let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
            let submitAction = UIAlertAction(title: "Done", style: .default) { (action) in
                if let textField = alertController.textFields?.first {
                    callback(textField.text ?? "")
                }
            }

            alertController.addAction(cancelAction)
            alertController.addAction(submitAction)

            currentViewController?.present(alertController, animated: true)
        }
        
        static func share(items: [Any], completed: ((UIActivity.ActivityType) -> ())? = nil){
            let controller = UIActivityViewController(
                activityItems: items,
                applicationActivities: nil)
            UIApplication.shared.windows.first?.rootViewController?.present(controller, animated: true, completion: nil)
            controller.completionWithItemsHandler = { activity, success, items, err in
                guard let activity, success else { return }
                completed?(activity)
            }
        }
        
        static func simpleCountDown(duration: Double, done: @escaping () -> ()) -> Timer {
            return Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { timer in
                done()
            }
        }
    }
    
//    class Socket {
//        static func safeEmit(event: String, args: SocketData..., showInternetError: Bool = false, callback: (([String: Any]) -> Void)? = nil){
//            if AppDelegate.SOCKET.status == .connected {
//                AppDelegate.SOCKET.emitWithAck(event, with: args).timingOut(after: 0) { data in
//                    callback?(data.first as? [String: Any] ?? [:])
//                }
//            } else {
//                if showInternetError {
////                    Alerts.showDefaultAlert(title: "No internet connection :(", message: "Please connect to the internet to proceed", action: nil)
//                }
//            }
//        }
//        
//        static func safeListener(event: String, response: @escaping ([String: Any]) -> Void){
////            AppDelegate.SOCKET.off(event)
//            removeListeners(events: event)
//            AppDelegate.SOCKET.on(event) { (data, ack) -> Void in
//                response(data.first as? [String: Any] ?? [:])
//            }
//        }
//        
//        static func removeListeners(events: String...){
//            for event in events {
//                AppDelegate.SOCKET.off(event)
//            }
//        }
//    }
    
    class Storage {
        static func save(key: String, value: Any){
            UserDefaults.standard.set(value, forKey: key)
        }
        
        static func get(key: String) -> Any? {
            return UserDefaults.standard.object(forKey: key)
        }
        
        static func remove(keys: String...){
            for key in keys {
                UserDefaults.standard.removeObject(forKey: key)
            }
        }
        
        static func removeAll(){
            let domain = Bundle.main.bundleIdentifier!
            UserDefaults.standard.removePersistentDomain(forName: domain)
            UserDefaults.standard.synchronize()
        }
    }
    
//    class Network: NSObject {
//        
//        struct DownloadTask {
//            let from: URL
//            let to: URL
//            let onProgress: ((Float) -> ())?
//            let completed: (() -> ())?
//            let failed: (() -> ())?
//        }
//        
////        static var uploadedFiles: [String: String] = [:]
//        
////    class Network: NSObject, URLSessionTaskDelegate {
//        static func simplePost(endpoint: String, postData: [String: Any] = [:], showError: Bool = false, completed: (([String: Any]) -> ())? = nil, error: ((String) -> ())? = nil){
//            // Replace this with your actual API endpoint URL
//            let url = URL(string: "https://api.dotblank.com/\(endpoint)")!
//            
////            print("URL", url.absoluteString)
//
//            // Prepare the data you want to send in the request body
////            let postData = ["phoneNumber": "8033786281"]
//            let jsonData = try? JSONSerialization.data(withJSONObject: postData)
//
//            // Create the request
//            var request = URLRequest(url: url)
//            request.httpMethod = "POST"
//            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
//            request.setValue("Bearer \(AuthMaster.shared.memberToken ?? "")", forHTTPHeaderField: "Authorization")
//            request.httpBody = jsonData
//
//            // Create a URLSession task to send the request
//            let task = URLSession.shared.dataTask(with: request) { data, response, err in
//                if let err = err as? NSError {
//                    print("Error: \(err)")
//                    switch err.code {
//                    case NSURLErrorNotConnectedToInternet, NSURLErrorDataNotAllowed:
//                        DispatchQueue.main.async {
//                            error?("No Internet Connection")
//                        }
//                    default: break
//                    }
//                    return
//                }
//
//                // Check if there is data returned
//                guard let data = data else {
//                    DispatchQueue.main.async {
//                        print("No data received")
//                        error?("No data received")
//                    }
//                    return
//                }
//
//                // Parse the response data if needed
//                do {
//                    guard let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
//                        DispatchQueue.main.async {
//                            error?("Couldn't parse response")
//                        }
//                        return
//                    }
//                    
//                    DispatchQueue.main.async {
//                        completed?(jsonResponse)
//                        ServerUpdates.shared.checkAllUpdates()
//                    }
//                } catch let e {
//                    if let errMessage = String(data: data, encoding: .utf8)
//                    {
//                        DispatchQueue.main.async {
//                            if errMessage == "signed-out" {
//                                AuthMaster.shared.logOut()
//                            } else if showError {
////                                print("Err Message", errMessage, (e as NSError).code)
////                                General.showAlert(title: "Error", messsage: (e as NSError).code == 3840 && errMessage.count >= 100 ? "Something .happened ! One sec" : errMessage, items: ["Okay"])
//                                General.showAlert(title: "One Sec !", messsage: (e as NSError).code == 3840 && errMessage.count >= 100 ? "Something .happened ! One sec" : errMessage, items: ["Okay"])
//                            }
//                            error?(errMessage)
//                        }
//                        return
//                    }
//                    
//                    DispatchQueue.main.async {
//                        error?("Error parsing response: \(e)")
//                    }
//                }
//            }
//
//            // Start the task
//            task.resume()
//        }
//        
//        static var uploadTasks: [URLSessionUploadTask] = []
////        static var downloadTasks: [URLSessionDownloadTask] = []
//        static var downloadTasks: [DownloadTask] = []
//        
//        static var tasksInProgress: [Int] = []
//        
////        static var downloadTaskDictionary: [URL: URL] = []
////        static var downloadDestinations: [URL] = []
//        
//        static func uploadFileToServer(fileURL: URL, directory: String, onProgress: ((Float) -> ())? = nil, completed: @escaping (String) -> (), failed: @escaping (String) -> ()?) {
////            if let data = uploadedFiles[fileURL.lastPathComponent] {
////                if data.isEmpty { return }
////
////                completed(data)
////                print("Already Uploaded")
////                return
////            }
//            
////            uploadedFiles[fileURL.lastPathComponent] = ""
////            print("Not Uploaded", fileURL.lastPathComponent)
//            
//            performUpload(endpoint: "file", urls: [fileURL], directory: directory, onProgress: onProgress, completed: completed, failed: failed)
//            
////            // Create the URLSession configuration
////            let sessionConfig = URLSessionConfiguration.default
////            let delegate = ServerUpdatesDelegate(onProgress: onProgress)
////            let session = URLSession(configuration: sessionConfig, delegate: delegate, delegateQueue: OperationQueue.main)
//////            let session = URLSession(configuration: sessionConfig)
////            let boundary = UUID().uuidString
////            let filePathKey = "file"
////
////            // Create the upload task
////            let request = NSMutableURLRequest(url: URL(string: "https://api.dotblank.com/upload/file?directory=\(directory)")!)
////            request.httpMethod = "POST"
////            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//            
////            do {
////                let folder = URL(filePath: NSTemporaryDirectory()).appending(path: "uploads")
////                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
////                let tempFileURL = folder.appendingPathExtension(boundary)
////
////                guard let outputStream = OutputStream(url: tempFileURL, append: false) else {
////                        throw OutputStream.OutputStreamError.unableToCreateFile(tempFileURL)
////                }
////
////                outputStream.open()
////                try outputStream.write("--\(boundary)\r\n")
////                try outputStream.write("Content-Disposition: form-data; name=\"\(filePathKey)\"; filename=\"\(fileURL.lastPathComponent)\"\r\n")
////                try outputStream.write("Content-Type: \(fileURL.mimeType)\r\n\r\n")
////                try outputStream.write(contentsOf: fileURL)
////                try outputStream.write("\r\n")
////                try outputStream.write("--\(boundary)--\r\n")
////                outputStream.close()
////
////                let uploadTask = session.uploadTask(with: request as URLRequest, fromFile: tempFileURL) { data, response, error in
//////                    uploadedFiles[fileURL.lastPathComponent] = nil
////                    uploadTasks.remove(at: 0)
////
////                    if !uploadTasks.isEmpty {
////                        uploadTasks[0].resume()
////                    }
////
////                    if let error = error as? NSError {
////                        print("Error: \(error)")
////                        switch error.code {
////                        case NSURLErrorNotConnectedToInternet, NSURLErrorDataNotAllowed:
////                            failed("No Internet Connection")
////                        default:
////                            failed("Upload Failed \(error.description)")
////                        }
////                        return
////                    }
////
////                    // Check if there is data returned
////                    guard let data = data else {
////                        print("No data received")
////                        failed("No data received")
////                        return
////                    }
////
////                    // Parse the response data if needed
////                    do {
////                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as! [String: Any]
////                        let fileName = jsonResponse["fileName"] as! String
//////                        self.uploadedFiles[fileURL.lastPathComponent] = fileName
////                        DispatchQueue.main.async {
////                            completed(fileName)
////                        }
////                    } catch {
////                        print("Error parsing response: \(error)")
////                        failed("Error parsing response: \(error)")
////                    }
////                }
////
////                // Start the upload task
//////                uploadTask.resume()
////                uploadTasks.append(uploadTask)
////                if uploadTasks.count == 1 {
//////                if uploadTasks.count == 1 && !tasksInProgress.contains(uploadTasks[0].taskIdentifier) {
//////                    print("Resume Task")
////                    uploadTasks[0].resume()
//////                    tasksInProgress.append(uploadTasks[0].taskIdentifier)
////                }
//////                print("Task Identifier", uploadTask.taskIdentifier)
////            } catch {
////                failed("Error \(error.localizedDescription)")
//////                uploadedFiles[fileURL.lastPathComponent] = nil
////            }
//        }
//        
//        static func uploadVideosToServer(videos: [URL], directory: String, onProgress: ((Float) -> ())? = nil, completed: @escaping (String) -> (), failed: @escaping (String) -> ()?) {
////            uploadedFiles[fileURL.lastPathComponent] = ""
//            
//            performUpload(endpoint: "videos", urls: videos, directory: directory, onProgress: onProgress, completed: completed, failed: failed)
//            
////            do {
////                let folder = URL(filePath: NSTemporaryDirectory()).appending(path: "uploads")
////                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
////                let tempFileURL = folder.appendingPathExtension(boundary)
////
////                guard let outputStream = OutputStream(url: tempFileURL, append: false) else {
////                        throw OutputStream.OutputStreamError.unableToCreateFile(tempFileURL)
////                }
////
////                outputStream.open()
////                for video in videos {
////                    try outputStream.write("--\(boundary)\r\n")
////                    try outputStream.write("Content-Disposition: form-data; name=\"\(filePathKey)\"; filename=\"\(video.lastPathComponent)\"\r\n")
////                    try outputStream.write("Content-Type: \(video.mimeType)\r\n\r\n")
////                    try outputStream.write(contentsOf: video)
////                    try outputStream.write("\r\n")
////                }
////                try outputStream.write("--\(boundary)--\r\n")
////                outputStream.close()
////
////                let uploadTask = session.uploadTask(with: request as URLRequest, fromFile: tempFileURL) { data, response, error in
//////                    uploadedFiles[fileURL.lastPathComponent] = nil
////                    uploadTasks.remove(at: 0)
////
////                    if !uploadTasks.isEmpty {
////                        uploadTasks[0].resume()
////                    }
////
////                    if let error = error as? NSError {
////                        print("Error: \(error)")
////                        switch error.code {
////                        case NSURLErrorNotConnectedToInternet, NSURLErrorDataNotAllowed:
////                            failed("No Internet Connection")
////                        default:
////                            failed("Upload Failed \(error.description)")
////                        }
////                        return
////                    }
////
////                    // Check if there is data returned
////                    guard let data = data else {
////                        print("No data received")
////                        failed("No data received")
////                        return
////                    }
////
////                    // Parse the response data if needed
////                    do {
////                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as! [String: Any]
////                        let fileName = jsonResponse["fileName"] as! String
//////                        self.uploadedFiles[fileURL.lastPathComponent] = fileName
////                        DispatchQueue.main.async {
////                            completed(fileName)
////                        }
////                    } catch {
////                        print("Error parsing response: \(error)")
////                        failed("Error parsing response: \(error)")
////                    }
////                }
////
////                // Start the upload task
//////                uploadTask.resume()
////                uploadTasks.append(uploadTask)
////                if uploadTasks.count == 1 {
//////                if uploadTasks.count == 1 && !tasksInProgress.contains(uploadTasks[0].taskIdentifier) {
//////                    print("Resume Task")
////                    uploadTasks[0].resume()
//////                    tasksInProgress.append(uploadTasks[0].taskIdentifier)
////                }
//////                print("Task Identifier", uploadTask.taskIdentifier)
////            } catch {
////                failed("Error \(error.localizedDescription)")
//////                uploadedFiles[fileURL.lastPathComponent] = nil
////            }
//        }
//        
//        static func performUpload(endpoint: String, urls: [URL], directory: String, onProgress: ((Float) -> ())? = nil, completed: @escaping (String) -> (), failed: @escaping (String) -> ()?) {
////            uploadedFiles[fileURL.lastPathComponent] = ""
//            
//            let sessionConfig = URLSessionConfiguration.default
//            let delegate = ServerUpdatesDelegate(onProgress: onProgress)
//            let session = URLSession(configuration: sessionConfig, delegate: delegate, delegateQueue: OperationQueue.main)
//            let boundary = UUID().uuidString
//            
//            // Create the upload task
//            let request = NSMutableURLRequest(url: URL(string: "https://api.dotblank.com/upload/\(endpoint)?directory=\(directory)")!)
//            request.httpMethod = "POST"
//            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
//            
//            do {
//                let folder = URL(filePath: NSTemporaryDirectory()).appending(path: "uploads")
//                try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
//                let tempFileURL = folder.appendingPathExtension(boundary)
//                
//                guard let outputStream = OutputStream(url: tempFileURL, append: false) else {
//                        throw OutputStream.OutputStreamError.unableToCreateFile(tempFileURL)
//                }
//
//                outputStream.open()
//                for url in urls {
//                    try outputStream.write("--\(boundary)\r\n")
//                    try outputStream.write("Content-Disposition: form-data; name=\"\(endpoint)\"; filename=\"\(url.lastPathComponent)\"\r\n")
//                    try outputStream.write("Content-Type: \(url.mimeType)\r\n\r\n")
//                    try outputStream.write(contentsOf: url)
//                    try outputStream.write("\r\n")
//                }
//                try outputStream.write("--\(boundary)--\r\n")
//                outputStream.close()
//                
//                let uploadTask = session.uploadTask(with: request as URLRequest, fromFile: tempFileURL) { data, response, error in
////                    uploadedFiles[fileURL.lastPathComponent] = nil
//                    uploadTasks.remove(at: 0)
//                    
//                    if !uploadTasks.isEmpty {
//                        uploadTasks[0].resume()
//                    }
//                    
//                    if let error = error as? NSError {
//                        print("Error: \(error)")
//                        switch error.code {
//                        case NSURLErrorNotConnectedToInternet, NSURLErrorDataNotAllowed:
//                            failed("No Internet Connection")
//                        default:
//                            failed("Upload Failed \(error.description)")
//                        }
//                        return
//                    }
//
//                    // Check if there is data returned
//                    guard let data = data else {
//                        print("No data received")
//                        failed("No data received")
//                        return
//                    }
//
//                    // Parse the response data if needed
//                    do {
//                        let jsonResponse = try JSONSerialization.jsonObject(with: data, options: []) as! [String: Any]
//                        let fileName = jsonResponse["fileName"] as! String
////                        self.uploadedFiles[fileURL.lastPathComponent] = fileName
//                        DispatchQueue.main.async {
//                            completed(fileName)
//                        }
//                    } catch {
//                        print("Error parsing response: \(error)")
//                        failed("Error parsing response: \(error)")
//                    }
//                }
//
//                // Start the upload task
////                uploadTask.resume()
//                uploadTasks.append(uploadTask)
//                if uploadTasks.count == 1 {
////                if uploadTasks.count == 1 && !tasksInProgress.contains(uploadTasks[0].taskIdentifier) {
////                    print("Resume Task")
//                    uploadTasks[0].resume()
////                    tasksInProgress.append(uploadTasks[0].taskIdentifier)
//                }
////                print("Task Identifier", uploadTask.taskIdentifier)
//            } catch {
//                failed("Error \(error.localizedDescription)")
////                uploadedFiles[fileURL.lastPathComponent] = nil
//            }
//        }
//        
////        func urlSession(_ session: URLSession, task: URLSessionTask, didSendBodyData bytesSent: Int64, totalBytesSent: Int64, totalBytesExpectedToSend: Int64) {
////
////        }
//        
//        static func startDownloadTask(){
////            DispatchQueue.global(qos: .background).asyncAfter(deadline: .now() + 5){
//            DispatchQueue.global(qos: .background).async {
//                guard let firstTask = downloadTasks.first else { return }
//                
//                if firstTask.to.existsLocally() {
//                    // MOVE ON TO NEXT TASK
////                    print("Move On")
//                    DispatchQueue.main.async {
//                        firstTask.completed?()
//                    }
//                    downloadTasks.remove(at: 0)
//                    startDownloadTask()
//                    return
//                }
//                
//                let delegate = ServerUpdatesDelegate(onProgress: firstTask.onProgress)
//                delegate.completed = { tempUrl in
//    //                print("Finished Downloading")
//                    
//    //                downloadTasks.remove(at: 0)
//    //                if !downloadTasks.isEmpty {
//    //                    downloadTasks[0].resume()
//    //                }
//                    
////                    print("Downloaded...", tempUrl.existsLocally(), tempUrl.absoluteString)
//
//                    do {
////                        print("Completed Download")
//                        if firstTask.to.existsLocally() {
////                            print("Removing...")
//                            firstTask.to.removeItem()
//                        }
////                        print("Temp URL", tempUrl.absoluteString, firstTask.to.absoluteString, "\n", firstTask.to.lastPathComponent.localURL().absoluteString, tempUrl.existsLocally())
////                        print("Move Item", tempUrl.absoluteString)
//                        try FileManager.default.moveItem(at: tempUrl, to: firstTask.to)
//                        DispatchQueue.main.async {
//    //                        completed()
//                            firstTask.completed?()
//                        }
//                    } catch {
//                        print("Error", error.localizedDescription, tempUrl.existsLocally())
//    //                    completion(error)
//                        DispatchQueue.main.async {
//                            firstTask.failed?()
//                        }
//                    }
//                    
////                    print("Tasks", downloadTasks.count)
//                    while !downloadTasks.isEmpty {
//                        downloadTasks.remove(at: 0)
//    //                    if downloadTasks.isEmpty { break }
//                        guard let task = downloadTasks.first else { break }
//                        
//                        if !task.to.existsLocally() {
////                            print("Doesn't Exist", task.to.absoluteString)
//                            self.startDownloadTask()
//                            break
//                        }
//                        
////                        print("Exists", task.to.absoluteString)
//                        DispatchQueue.main.async {
//                            task.completed?()
//                        }
//                    }
//                }
//                
//                let session = URLSession(configuration: URLSessionConfiguration.default, delegate: delegate, delegateQueue: OperationQueue.main)
//                let task = session.downloadTask(with: firstTask.from)
//    //            print("\nStart Download", firstTask.from.absoluteString)
//                task.resume()
//            }
//        }
//        
//        static func downloadFile(from url: URL, destinationURL: URL, isPriority: Bool = false, onProgress: ((Float) -> ())? = nil, completed: @escaping () -> (), failed: @escaping () -> ()){
////            DispatchQueue.global(qos: .background).async { [self] in
//            let newDownloadTask = DownloadTask(from: url, to: destinationURL, onProgress: onProgress, completed: completed, failed: failed)
//            if isPriority { downloadTasks.insert(newDownloadTask, at: 0) }
//            else { downloadTasks.append(newDownloadTask) }
//            
//            if downloadTasks.count == 1 {
//                startDownloadTask()
//            }
////            }
//            
////        static func downloadFile(from url: URL, destinationURL: URL, delegate: URLSessionTaskDelegate? = nil, completed: @escaping () -> (), failed: @escaping () -> ()){
//            
////            print("Download From", destinationURL.absoluteString)
//            
////            let newDownloadTask = DownloadTask(from: url, to: destinationURL, onProgress: onProgress, completed: completed, failed: failed)
////            downloadTasks.append(newDownloadTask)
////
////            if downloadTasks.count == 1 {
////                startDownloadTask()
////            }
//            
////            downloadTasks.append(task)
////            downloadDestinations.append(destinationURL)
////            print("Download From", destinationURL.absoluteString)
////            if downloadTasks.count == 1 {
//////                print("Start Download task")
////                downloadTasks[0].resume()
//////                print("Start Downloading", url.absoluteString)
//////                nextDownloadTask()
////            }
//        }
//        
//        static func getImageFromURL(url: URL, completed: @escaping (UIImage) -> ()){
//            if let image = url.lastPathComponent.localURL().getAssocImage() {
//                completed(image)
//                return
//            }
//            
//            URLSession.shared.dataTask(with: url) { data, response, error in
//                guard
//                    let httpURLResponse = response as? HTTPURLResponse, httpURLResponse.statusCode == 200,
//                    let mimeType = response?.mimeType, mimeType.hasPrefix("image"),
//                    let data = data, error == nil,
//                    let image = UIImage(data: data)
//                    else { return }
//                
//                do {
//                    try image.pngData()?.write(to: url.lastPathComponent.localURL())
//                } catch {
//                    print("Image not saved")
//                }
//                
//                DispatchQueue.main.async() {
//                    completed(image)
//                }
//            }.resume()
//        }
//        
//        static func getImageFromVideoURL(url: URL, completed: @escaping (UIImage) -> ()){
//            DispatchQueue.global(qos: .background).async {
//                let asset: AVAsset = AVAsset(url: url)
//                let imageGenerator = AVAssetImageGenerator(asset: asset)
//
//                do {
//                    let thumbnailImage = try imageGenerator.copyCGImage(at: CMTimeMake(value: 1, timescale: 60), actualTime: nil)
//                    DispatchQueue.main.async {
//                        completed(UIImage(cgImage: thumbnailImage))
//                    }
//                } catch let error {
//                    print(error)
//                }
//            }
//        }
//        
////        static func nextDownloadTask(){
////            if downloadTasks.isEmpty { return }
////
////            if downloadDestinations[0].existsLocally() {
////
////                downloadTasks.remove(at: 0)
////                downloadDestinations.remove(at: 0)
////                nextDownloadTask()
////            }
////
////            downloadTasks[0].resume()
//////                    print("Start Downloading Next")
////        }
//    }
}
