// MARK: - GeminiModels.swift  AIzaSyDeKZRT21892LO6NjoSWdWgq3OfXeiOG1c


import Foundation

// MARK: - Request Body
struct GeminiRequest: Codable {
    let contents: [Content]
    let safetySettings: [SafetySetting]
    let generationConfig: GenerationConfig
}

struct Content: Codable {
    let parts: [Part]
}

struct Part: Codable {
    let text: String
}

struct SafetySetting: Codable {
    let category: String
    let threshold: String
}

struct GenerationConfig: Codable {
    let responseMimeType: String
}

// MARK: - Response Body
struct GeminiResponse: Codable {
    let candidates: [Candidate]
}

struct Candidate: Codable {
    let content: Content
}

// MARK: - Parsed AI Plan
struct AIPlanResponse: Codable { // Changed from Decodable to Codable
    let schedule: [AIScheduleItem]
    let recommendedDiet: AISection
    let recommendedFoods: AISection
    let supplementsAndTreats: AISection
    let disclaimer: String
}

struct AIScheduleItem: Codable { // Changed from Decodable to Codable
    let name: String
    let time: String // "HH:mm"
    let portionInGrams: Int
}

struct AISection: Codable { // Changed from Decodable to Codable
    let title: String
    let content: String
    let emoji: String
}


class GeminiService {
    
    static let shared = GeminiService()
    
    private let urlString = "https://generativelanguage.googleapis.com/v1beta/models/gemini-flash-latest:generateContent"
    private let apiKey = "AIzaSyA64dB7fiTRzuDi2bvQa2yhGlrR8svlZG8" // 👈 PASTE YOUR KEY HERE
    
    private init() {}
    
    func generateMealPlan(
        petType: PetType,
        breed: String,
        age: String,
        weight: Double,
        activityLevel: ActivityLevel,
        allergies: String?,
        favoriteFoods: String?
    ) async throws -> AIPlanResponse {
        guard let url = URL(string: "\(urlString)?key=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let prompt = createPrompt(petType: petType, breed: breed, age: age, weight: weight, activityLevel: activityLevel, allergies: allergies, favoriteFoods: favoriteFoods)
        
        let requestBody = GeminiRequest(
            contents: [Content(parts: [Part(text: prompt)])],
            safetySettings: [
                SafetySetting(category: "HARM_CATEGORY_HARASSMENT", threshold: "BLOCK_ONLY_HIGH"),
                SafetySetting(category: "HARM_CATEGORY_HATE_SPEECH", threshold: "BLOCK_ONLY_HIGH"),
                SafetySetting(category: "HARM_CATEGORY_SEXUALLY_EXPLICIT", threshold: "BLOCK_ONLY_HIGH"),
                SafetySetting(category: "HARM_CATEGORY_DANGEROUS_CONTENT", threshold: "BLOCK_ONLY_HIGH")
            ],
            generationConfig: GenerationConfig(responseMimeType: "application/json")
        )
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            if let httpResponse = response as? HTTPURLResponse {
                print("🔴 Bad Status Code: \(httpResponse.statusCode)")
                if let responseBody = String(data: data, encoding: .utf8) {
                    print("🔴 Server Response Body: \(responseBody)")
                }
            }
            throw URLError(.badServerResponse)
        }
        
        do {
            let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
            guard let rawText = geminiResponse.candidates.first?.content.parts.first?.text else {
                throw NSError(domain: "GeminiService", code: 1, userInfo: [NSLocalizedDescriptionKey: "No content in response"])
            }
            
            let jsonData = Data(rawText.utf8)
            let planResponse = try JSONDecoder().decode(AIPlanResponse.self, from: jsonData)
            return planResponse
            
        } catch {
            print("🔴 JSON Decoding Error: \(error)")
            if let responseBody = String(data: data, encoding: .utf8) {
                print("🔴 Raw Server Response: \(responseBody)")
            }
            throw error
        }
    }
    
    private func createPrompt(
        petType: PetType,
        breed: String,
        age: String,
        weight: Double,
        activityLevel: ActivityLevel,
        allergies: String?,
        favoriteFoods: String?
    ) -> String {
        var petDetails = """
        - Pet Type: \(petType.rawValue)
        - Breed: \(breed)
        - Age: \(age)
        - Weight: \(weight) kg
        - Activity Level: \(activityLevel.rawValue)
        """
        
        if let allergies = allergies, !allergies.isEmpty {
            petDetails += "\n- Known Allergies: \(allergies)"
        }
        if let favoriteFoods = favoriteFoods, !favoriteFoods.isEmpty {
            petDetails += "\n- Favorite Foods: \(favoriteFoods)"
        }
        
        return """
        You are an expert veterinary nutritionist AI. Your task is to create a personalized daily meal plan for a pet.
        Your response MUST be a valid JSON object. Do not include any text, markdown, or code formatting before or after the JSON.
        The user is only interested in pet nutrition. If the prompt seems unrelated to pets, output a JSON with an error message in the disclaimer field.
        
        Pet Details:
        \(petDetails)
        
        Generate a concise, easy-to-understand meal plan.
        For lists within 'content' fields, use Markdown format (e.g., "- Item 1\\n- Item 2"). DO NOT use HTML tags like <ul> or <li>.
        
        The JSON object must have this exact structure:
        {
          "schedule": [
            { "name": "Morning Meal", "time": "HH:mm", "portionInGrams": <number> },
            { "name": "Evening Meal", "time": "HH:mm", "portionInGrams": <number> }
          ],
          "recommendedDiet": { "title": "Recommended Diet", "content": "A brief description of the ideal diet type.", "emoji": "🥣" },
          "recommendedFoods": { "title": "Recommended Foods", "content": "A list of 3-5 specific food types or ingredients in a Markdown list.", "emoji": "🥩" },
          "supplementsAndTreats": { "title": "Supplements & Treats", "content": "Suggestions for beneficial supplements and healthy treats.", "emoji": "💊" },
          "disclaimer": "This is a recommendation, not a substitute for professional veterinary advice. Always consult your vet."
        }
        """
    }
    
    struct WeightAnalysisResponse: Decodable {
        let idealWeightRange: String
        let assessment: String
    }
    
    func analyzeWeight(
        petType: PetType,
        breed: String,
        age: String,
        currentWeight: Double
    ) async throws -> WeightAnalysisResponse {
        guard let url = URL(string: "\(urlString)?key=\(apiKey)") else {
            throw URLError(.badURL)
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let prompt = createWeightAnalysisPrompt(petType: petType, breed: breed, age: age, currentWeight: currentWeight)
        
        let requestBody = GeminiRequest(
            contents: [Content(parts: [Part(text: prompt)])],
            safetySettings: [/* ... same as before ... */],
            generationConfig: GenerationConfig(responseMimeType: "application/json")
        )
        request.httpBody = try JSONEncoder().encode(requestBody)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            // ... error handling ...
            throw URLError(.badServerResponse)
        }
        
        let geminiResponse = try JSONDecoder().decode(GeminiResponse.self, from: data)
        guard let rawText = geminiResponse.candidates.first?.content.parts.first?.text else {
            throw NSError(domain: "GeminiService", code: 1, userInfo: [NSLocalizedDescriptionKey: "No content in response"])
        }
        
        let jsonData = Data(rawText.utf8)
        return try JSONDecoder().decode(WeightAnalysisResponse.self, from: jsonData)
    }
    
    private func createWeightAnalysisPrompt(
        petType: PetType,
        breed: String,
        age: String,
        currentWeight: Double
    ) -> String {
        return """
            You are a veterinary expert. Analyze the provided pet data.
            Your response MUST be a valid JSON object. Do not include any text before or after the JSON.
            
            Pet Details:
            - Type: \(petType.rawValue)
            - Breed: \(breed)
            - Age: \(age)
            - Current Weight: \(currentWeight) kg
            
            Provide a brief analysis based on typical standards for the breed.
            
            The JSON object must have this exact structure:
            {
              "idealWeightRange": "A string representing the ideal weight range (e.g., '12-15 kg').",
              "assessment": "A brief, one-sentence assessment of the current weight (e.g., 'The current weight is within the ideal range for an adult \(breed).')."
            }
            """
    }
}
