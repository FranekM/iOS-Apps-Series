//
//  WebRequests.swift
//  ShoppingList
//
//  Created by user251348 on 12/22/24.
//

import Foundation

struct WebRequests {
    
    static var shared: WebRequests = WebRequests()
    
    private let productsEndpoint = "/products"
    private let ordersEndpoint = "/orders"
    private let apiKey = "YOUR_NGROK_API_KEY"
    private let ngrokApiUrl = "https://api.ngrok.com/endpoints"
    private let ngrokTunnelName = "prog_iOS-ShoppingList"
    
    private var ngrokEndpointUrl: String = ""
    
    private func genericGetRequest(url: String, headers: [(String, String)]) async throws -> Data {
        
        guard let url = URL(string: url) else {
            fatalError("Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, _) = try await URLSession.shared.data(for: request)
        
//        if let dataString = String(data: data, encoding: .utf8) {
//            print(dataString)
//        } else {
//            print("Unalbe to convert data to string")
//        }
        
        return data
        
    }
    
    private func genericPostRequest(url: String, body: Data) async throws -> (Data, URLResponse){
        
        guard let url = URL(string: url) else {
            fatalError("Invalid URL")
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.httpBody = body
        
        let (data, res) = try await URLSession.shared.data(for: request)
        
        return (data, res)
    }
    
    func getNgrokEndpoint() async throws -> String {
        
        let data = try await genericGetRequest(
            url: ngrokApiUrl,
            headers: [
                ("Authorization", "Bearer " + apiKey),
                ("Ngrok-Version", "2")
            ]
        )
        
        do {
            if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                let endpoints: [[String: Any]] = json["endpoints"] as! [[String: Any]]
                for endpoint in endpoints {
                    if let endpointName = endpoint["name"] as? String, endpointName == ngrokTunnelName, let url = endpoint["url"] as? String {
                        print("ngrok endpoint url: " + url)
                        return url
                    }
                }
            }
        } catch {
            fatalError("Error loading or parsing JSON: \(error)")
        }
        
        fatalError("No url found")
    }
    
    func fetchData<T: Decodable>(apiEnpoint: String, type: T.Type, updateMethod: @escaping (T) -> Void) async throws -> Void {
        let data = try await genericGetRequest(url: apiEnpoint, headers: [])
        
        do {
            let decodedEntries = try JSONDecoder().decode(type, from: data)
            DispatchQueue.main.async { updateMethod(decodedEntries) }
        } catch {
            fatalError("Error loading or parsing JSON: \(error)")
        }
    }
    
    func downloadAndSave(updateNgrokEndpointUrl: Bool = true) {
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            Task {
                try await fetchData(
                    apiEnpoint: ngrokEndpointUrl + productsEndpoint,
                    type: [CategoryJSON].self,
                    updateMethod: { entries in
                        PersistenceController.shared.updateCoreDataCategory(with: entries)
                    })
            }
            
            Task {
                try await fetchData(
                    apiEnpoint: ngrokEndpointUrl + ordersEndpoint,
                    type: [OrderJSON].self,
                    updateMethod: { entries in
                        PersistenceController.shared.updateCoreDataOrder(with: entries)
                    })
            }
        }
        
    }
    
}
