//
//  WebRequests.swift
//  ShoppingList
//
//  Created by user251348 on 12/22/24.
//

import Foundation

struct WebRequests {
    
    static var shared: WebRequests = WebRequests()
    
    private let crednetialsEndpoint = "/credentials"
    private let paymentMockEndpoint = "/payment-mock"
    private let productsEndpoint = "/products"
    private let personsEndpoint = "/persons"
    private let ordersEndpoint = "/orders"
    private let logInEndpoint = "/login"
    private let apiKey = "YOUR_NGROK_API_KEY" // only for development stage in private repo
    private let ngrokApiUrl = "https://api.ngrok.com/endpoints"
    private let ngrokTunnelName = "prog_iOS-ShoppingList"
    
    private let debugResponseData: Bool = false
    
    public var ngrokEndpointUrl: String = ""
    
    private func httpRequest(
        urlBase: String,
        httpMethod: String = "GET",
        urlParams: [String: String] = [:],
        headers: [String: String] = [:],
        body: Optional<Data> = nil)
    async throws -> (Data, URLResponse){
        
        var urlComponents = URLComponents(string: urlBase)!
        
        urlComponents.queryItems = urlParams.map {
            URLQueryItem(name: $0.key, value: $0.value)
        }
        
        guard let url = urlComponents.url else {
            fatalError("Invalid URL")
        }
        
        print(urlComponents.url ?? "unknown url")
        
        var request = URLRequest(url: url)
        request.httpMethod = httpMethod
        if let body = body {
            request.httpBody = body
        }
        for (key, value) in headers {
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        let (data, res) = try await URLSession.shared.data(for: request)
        
        if debugResponseData {
            if let dataString = String(data: data, encoding: .utf8) {
                print(dataString)
            } else {
                print("Unalbe to convert data to string")
            }
        }
        
        return (data, res)
    }
    
    func getNgrokEndpoint() async throws -> String {
        
        let (data, _) = try await httpRequest(
            urlBase: ngrokApiUrl,
            httpMethod: "GET",
            urlParams: [:],
            headers: [
                "Authorization": "Bearer " + apiKey,
                "Ngrok-Version": "2"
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
        let (data, _) = try await httpRequest(urlBase: apiEnpoint, httpMethod: "GET")
        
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
                    apiEnpoint: WebRequests.shared.ngrokEndpointUrl + productsEndpoint,
                    type: [CategoryJSON].self,
                    updateMethod: { entries in
                        PersistenceController.shared.updateCoreDataCategory(with: entries)
                    })
            }
            
            Task {
                try await fetchData(
                    apiEnpoint: WebRequests.shared.ngrokEndpointUrl + ordersEndpoint,
                    type: [OrderJSON].self,
                    updateMethod: { entries in
                        PersistenceController.shared.updateCoreDataOrder(with: entries)
                    })
            }
        }
        
    }
    
    func postPayment(
        payment: PaymentJSON,
        doAfter: @escaping () -> Void,
        updateNgrokEndpointUrl: Bool = true
    ){
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(payment)
                let (_, res) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + paymentMockEndpoint,
                    httpMethod: "POST",
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                guard let httpResponse = res as? HTTPURLResponse else {
                    print("Invalid response")
                    return
                }
                doAfter()
            } catch {
                fatalError("Cannot post credentials")
            }
        }
    }
    
    func postCredentials(
        crednetials: OAuthCredentialsJSON,
        updateNgrokEndpointUrl: Bool = true
    ) {
        
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(crednetials)
                let (_, res) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + crednetialsEndpoint,
                    httpMethod: "POST",
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                guard let httpResponse = res as? HTTPURLResponse else {
                    print("Invalid response")
                    return
                }
            } catch {
                fatalError("Cannot post credentials")
            }
        }
        
    }
    
    func signIn(
        login: LoginTemp,
        doAfter: @escaping (_: Bool) -> Void,
        updateNgrokEndpointUrl: Bool = true
    ) {
        let log = LoginJSON(
            username: login.username,
            password: login.password
        )
        
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(log)
                let (_, res) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + logInEndpoint,
                    httpMethod: "POST",
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                guard let httpResponse = res as? HTTPURLResponse else {
                    print("Invalid response")
                    return
                }
                let success = (200...299).contains(httpResponse.statusCode)
                doAfter(success)
            } catch {
                fatalError("Cannot post order")
            }
        }
        
    }
    
    func postPerson(
        person: PersonTemp,
        doAfter: @escaping () -> Void,
        updateNgrokEndpointUrl: Bool = true
    ) {
        let per = PersonJSON(
            id: person.id,
            name: person.name,
            lastName: person.lastName,
            email: person.email,
            password: person.password,
            agreement1: person.agreement1,
            agreement2: person.agreement2
        )
        
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(per)
                let (_, _) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + personsEndpoint,
                    httpMethod: "POST",
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                doAfter()
            } catch {
                fatalError("Cannot post order")
            }
        }
    }
    
    func postProduct(
        product: ProductTemp,
        categoryId: UUID,
        doAfter: @escaping () -> Void,
        updateNgrokEndpointUrl: Bool = true
    ) {
        var se: [SpecificationEntryJSON] = []
        for entry in product.specifications {
            print(entry)
            let ent = SpecificationEntryJSON(
                id: entry.id,
                key: entry.key,
                value: entry.value
            )
            se.append(ent)
        }
        let prod = ProductJSON(
            id: product.id,
            name: product.name,
            desc: product.desc,
            price: product.price,
            isAvailable: product.isAvailable,
            quantity: product.quantity,
            specificationEntries: se
        )
        
        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(prod)
                let (_, _) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + productsEndpoint,
                    httpMethod: "POST",
                    urlParams: ["categoryId": categoryId.uuidString],
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                // let resDataString = String(data: resData, encoding: .utf8) ?? "response data not readable"
                doAfter()
            } catch {
                fatalError("Cannot post order")
            }
        }
    }
    
    func postOrderFromCart(cartEntries: [CartEntryTemp], customerName: String, updateNgrokEndpointUrl: Bool = true) {
        let newStatus = OrderStatusJSON(
            id: UUID(),
            date: Date(),
            status: OrderStatusEnumJSON.pending
        )
        var newEntries: [OrderEntryJSON] = []
        for entry in cartEntries {
            if let prodId = entry.product.id {
                let newEntry = OrderEntryJSON(
                    id: UUID(),
                    quantity: entry.quantity,
                    productId: prodId
                )
                newEntries.append(newEntry)
            }
        }
        let newOrder = OrderJSON(
            id: UUID(),
            customerName: customerName,
            orderDate: Date(),
            orderEntries: newEntries,
            statusHistory: [newStatus]
        )

        Task {
            if updateNgrokEndpointUrl || ngrokEndpointUrl == "" {
                WebRequests.shared.ngrokEndpointUrl = try await getNgrokEndpoint()
            }
            
            do {
                let data = try JSONEncoder().encode(newOrder)
                (_, _) = try await httpRequest(
                    urlBase: WebRequests.shared.ngrokEndpointUrl + ordersEndpoint,
                    httpMethod: "POST",
                    headers: ["Content-Type": "application/json"],
                    body: data
                )
                print("order posted")
            } catch {
                fatalError("Cannot post order")
            }
        }
        
    }
    
}
