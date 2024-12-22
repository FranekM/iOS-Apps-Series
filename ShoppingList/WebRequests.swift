//
//  WebRequests.swift
//  ShoppingList
//
//  Created by user251348 on 12/22/24.
//

import Foundation

struct WebRequests {
    
    static let shared: WebRequests = WebRequests()
    
    private func genericRequest(url: String, headers: [(String, String)], toDo: @escaping (Data) -> Void ) {
        
        guard let url = URL(string: url) else {
            fatalError("Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            
            if let error = error {
                DispatchQueue.main.async { fatalError(error.localizedDescription) }
            }
            
            guard let data = data else {
                DispatchQueue.main.async { fatalError("No data received") }
                return
            }
            
            toDo(data)
            
            if let dataString = String(data: data, encoding: .utf8) {
                print(dataString)
            } else {
                print("Unalbe to convert data to string")
            }
        }
        
        task.resume()
        
    }
    
    func getNgrokEndpoint() -> Void {
        genericRequest(
            url: "https://api.ngrok.com/endpoints",
            headers: [
                ("Authorization", "Bearer YOUR_NGROK_API_KEY"),
                ("Ngrok-Version", "2")
            ],
            toDo: { data in
            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    let endpoints: [[String: Any]] = json["endpoints"] as! [[String: Any]]
                    for endpoint in endpoints {
                        if let endpointName = endpoint["name"] as? String, endpointName == "my-tunnel", let url = endpoint["url"] as? String {
                            print(url)
                        }
                    }
                }
            } catch {
                fatalError("Error loading or parsing JSON: \(error)")
            }
        })
    }
    
    func fetchData<T: Decodable>(apiEnpoint: String, type: T.Type, updateMethod: @escaping (T) -> Void) -> Void {
        genericRequest(
            url: apiEnpoint,
            headers: [],
            toDo: { data in
                do {
                    let decodedEntries = try JSONDecoder().decode(type, from: data)
                    DispatchQueue.main.async { updateMethod(decodedEntries) }
                } catch {
                    fatalError("Error loading or parsing JSON: \(error)")
                }
            }
        )
    }
    
}
