import Foundation

enum AnyJSON {
    case string(String)
    case number(Double)
    case bool(Bool)
    case null
    case array([AnyJSON])
    case object([String: AnyJSON])
    
    var stringValue: String? {
        if case .string(let value) = self {
            return value
        }
        return nil
    }
    
    var doubleValue: Double? {
        if case .number(let value) = self {
            return value
        }
        return nil
    }
    
    var boolValue: Bool? {
        if case .bool(let value) = self {
            return value
        }
        return nil
    }
    
    var arrayValue: [AnyJSON]? {
        if case .array(let value) = self {
            return value
        }
        return nil
    }
    
    var objectValue: [String: AnyJSON]? {
        if case .object(let value) = self {
            return value
        }
        return nil
    }
}

extension String {
    var uuidString: String {
        return self
    }
} 