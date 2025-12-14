import Foundation

struct AppUser: Identifiable, Codable, Equatable {
    let id: String
    let email: String
    let name: String
    let handicap: Double?
    let location: String?
    let profileImageUrl: String?
    let gender: String?
    let tournamentsPlayed: Int?
    let quickMatchesPlayed: Int?
    let achievements: [String: Any]?
    let phone: String?
    let role: String?
    let aud: String?
    let encryptedPassword: String?
    let emailConfirmedAt: Date?
    let invitedAt: Date?
    let confirmationToken: String?
    let confirmationSentAt: Date?
    let recoveryToken: String?
    let recoverySentAt: Date?
    let emailChangeTokenNew: String?
    let emailChange: String?
    let emailChangeSentAt: Date?
    let lastSignInAt: Date?
    let rawAppMetaData: [String: Any]?
    let rawUserMetaData: [String: Any]?
    let isSuperAdmin: Bool?
    let phoneConfirmedAt: Date?
    let phoneChange: String?
    let phoneChangeToken: String?
    let phoneChangeSentAt: Date?
    let confirmedAt: Date?
    let emailChangeTokenCurrent: String?
    let emailChangeConfirmStatus: Int?
    let bannedUntil: Date?
    let reauthenticationToken: String?
    let reauthenticationSentAt: Date?
    let isSsoUser: Bool?
    let deletedAt: Date?
    let isAnonymous: Bool?
    let createdAt: Date?
    let updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id, email, name, handicap, location
        case profileImageUrl = "profile_image_url"
        case gender
        case tournamentsPlayed = "tournaments_played"
        case quickMatchesPlayed = "quick_matches_played"
        case achievements
        case phone, role, aud
        case encryptedPassword = "encrypted_password"
        case emailConfirmedAt = "email_confirmed_at"
        case invitedAt = "invited_at"
        case confirmationToken = "confirmation_token"
        case confirmationSentAt = "confirmation_sent_at"
        case recoveryToken = "recovery_token"
        case recoverySentAt = "recovery_sent_at"
        case emailChangeTokenNew = "email_change_token_new"
        case emailChange = "email_change"
        case emailChangeSentAt = "email_change_sent_at"
        case lastSignInAt = "last_sign_in_at"
        case rawAppMetaData = "raw_app_meta_data"
        case rawUserMetaData = "raw_user_meta_data"
        case isSuperAdmin = "is_super_admin"
        case phoneConfirmedAt = "phone_confirmed_at"
        case phoneChange = "phone_change"
        case phoneChangeToken = "phone_change_token"
        case phoneChangeSentAt = "phone_change_sent_at"
        case confirmedAt = "confirmed_at"
        case emailChangeTokenCurrent = "email_change_token_current"
        case emailChangeConfirmStatus = "email_change_confirm_status"
        case bannedUntil = "banned_until"
        case reauthenticationToken = "reauthentication_token"
        case reauthenticationSentAt = "reauthentication_sent_at"
        case isSsoUser = "is_sso_user"
        case deletedAt = "deleted_at"
        case isAnonymous = "is_anonymous"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        email = try container.decode(String.self, forKey: .email)
        name = try container.decode(String.self, forKey: .name)
        handicap = try container.decodeIfPresent(Double.self, forKey: .handicap)
        location = try container.decodeIfPresent(String.self, forKey: .location)
        profileImageUrl = try container.decodeIfPresent(String.self, forKey: .profileImageUrl)
        gender = try container.decodeIfPresent(String.self, forKey: .gender)
        tournamentsPlayed = try container.decodeIfPresent(Int.self, forKey: .tournamentsPlayed)
        quickMatchesPlayed = try container.decodeIfPresent(Int.self, forKey: .quickMatchesPlayed)
        phone = try container.decodeIfPresent(String.self, forKey: .phone)
        role = try container.decodeIfPresent(String.self, forKey: .role)
        aud = try container.decodeIfPresent(String.self, forKey: .aud)
        encryptedPassword = try container.decodeIfPresent(String.self, forKey: .encryptedPassword)
        emailConfirmedAt = try container.decodeIfPresent(Date.self, forKey: .emailConfirmedAt)
        invitedAt = try container.decodeIfPresent(Date.self, forKey: .invitedAt)
        confirmationToken = try container.decodeIfPresent(String.self, forKey: .confirmationToken)
        confirmationSentAt = try container.decodeIfPresent(Date.self, forKey: .confirmationSentAt)
        recoveryToken = try container.decodeIfPresent(String.self, forKey: .recoveryToken)
        recoverySentAt = try container.decodeIfPresent(Date.self, forKey: .recoverySentAt)
        emailChangeTokenNew = try container.decodeIfPresent(String.self, forKey: .emailChangeTokenNew)
        emailChange = try container.decodeIfPresent(String.self, forKey: .emailChange)
        emailChangeSentAt = try container.decodeIfPresent(Date.self, forKey: .emailChangeSentAt)
        lastSignInAt = try container.decodeIfPresent(Date.self, forKey: .lastSignInAt)
        // Decodificar rawAppMetaData y rawUserMetaData como Data
        if let rawAppMetaDataData = try? container.decodeIfPresent(Data.self, forKey: .rawAppMetaData) {
            rawAppMetaData = try? JSONSerialization.jsonObject(with: rawAppMetaDataData) as? [String: Any]
        } else {
            rawAppMetaData = nil
        }
        
        if let rawUserMetaDataData = try? container.decodeIfPresent(Data.self, forKey: .rawUserMetaData) {
            rawUserMetaData = try? JSONSerialization.jsonObject(with: rawUserMetaDataData) as? [String: Any]
        } else {
            rawUserMetaData = nil
        }
        isSuperAdmin = try container.decodeIfPresent(Bool.self, forKey: .isSuperAdmin)
        phoneConfirmedAt = try container.decodeIfPresent(Date.self, forKey: .phoneConfirmedAt)
        phoneChange = try container.decodeIfPresent(String.self, forKey: .phoneChange)
        phoneChangeToken = try container.decodeIfPresent(String.self, forKey: .phoneChangeToken)
        phoneChangeSentAt = try container.decodeIfPresent(Date.self, forKey: .phoneChangeSentAt)
        confirmedAt = try container.decodeIfPresent(Date.self, forKey: .confirmedAt)
        emailChangeTokenCurrent = try container.decodeIfPresent(String.self, forKey: .emailChangeTokenCurrent)
        emailChangeConfirmStatus = try container.decodeIfPresent(Int.self, forKey: .emailChangeConfirmStatus)
        bannedUntil = try container.decodeIfPresent(Date.self, forKey: .bannedUntil)
        reauthenticationToken = try container.decodeIfPresent(String.self, forKey: .reauthenticationToken)
        reauthenticationSentAt = try container.decodeIfPresent(Date.self, forKey: .reauthenticationSentAt)
        isSsoUser = try container.decodeIfPresent(Bool.self, forKey: .isSsoUser)
        deletedAt = try container.decodeIfPresent(Date.self, forKey: .deletedAt)
        isAnonymous = try container.decodeIfPresent(Bool.self, forKey: .isAnonymous)
        createdAt = try container.decodeIfPresent(Date.self, forKey: .createdAt)
        updatedAt = try container.decodeIfPresent(Date.self, forKey: .updatedAt)
        
        // Decodificar achievements tolerando diccionario o string base64
        if let achievementsData = try? container.decodeIfPresent(Data.self, forKey: .achievements) {
            if let achievementsDict = try? JSONSerialization.jsonObject(with: achievementsData) as? [String: Any] {
                achievements = achievementsDict
            } else {
                achievements = nil
            }
        } else if let achievementsString = try? container.decodeIfPresent(String.self, forKey: .achievements) {
            // Si es un string base64 vacío ("e30="), lo tratamos como diccionario vacío
            if achievementsString == "e30=" {
                achievements = [:]
            } else {
                achievements = nil
            }
        } else {
            achievements = nil
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(email, forKey: .email)
        try container.encode(name, forKey: .name)
        try container.encodeIfPresent(handicap, forKey: .handicap)
        try container.encodeIfPresent(location, forKey: .location)
        try container.encodeIfPresent(profileImageUrl, forKey: .profileImageUrl)
        try container.encodeIfPresent(gender, forKey: .gender)
        try container.encodeIfPresent(tournamentsPlayed, forKey: .tournamentsPlayed)
        try container.encodeIfPresent(quickMatchesPlayed, forKey: .quickMatchesPlayed)
        try container.encodeIfPresent(phone, forKey: .phone)
        try container.encodeIfPresent(role, forKey: .role)
        try container.encodeIfPresent(aud, forKey: .aud)
        try container.encodeIfPresent(encryptedPassword, forKey: .encryptedPassword)
        try container.encodeIfPresent(emailConfirmedAt, forKey: .emailConfirmedAt)
        try container.encodeIfPresent(invitedAt, forKey: .invitedAt)
        try container.encodeIfPresent(confirmationToken, forKey: .confirmationToken)
        try container.encodeIfPresent(confirmationSentAt, forKey: .confirmationSentAt)
        try container.encodeIfPresent(recoveryToken, forKey: .recoveryToken)
        try container.encodeIfPresent(recoverySentAt, forKey: .recoverySentAt)
        try container.encodeIfPresent(emailChangeTokenNew, forKey: .emailChangeTokenNew)
        try container.encodeIfPresent(emailChange, forKey: .emailChange)
        try container.encodeIfPresent(emailChangeSentAt, forKey: .emailChangeSentAt)
        try container.encodeIfPresent(lastSignInAt, forKey: .lastSignInAt)
        // Codificar rawAppMetaData y rawUserMetaData como Data
        if let rawAppMetaData = rawAppMetaData {
            let rawAppMetaDataData = try JSONSerialization.data(withJSONObject: rawAppMetaData)
            try container.encode(rawAppMetaDataData, forKey: .rawAppMetaData)
        }
        
        if let rawUserMetaData = rawUserMetaData {
            let rawUserMetaDataData = try JSONSerialization.data(withJSONObject: rawUserMetaData)
            try container.encode(rawUserMetaDataData, forKey: .rawUserMetaData)
        }
        try container.encodeIfPresent(isSuperAdmin, forKey: .isSuperAdmin)
        try container.encodeIfPresent(phoneConfirmedAt, forKey: .phoneConfirmedAt)
        try container.encodeIfPresent(phoneChange, forKey: .phoneChange)
        try container.encodeIfPresent(phoneChangeToken, forKey: .phoneChangeToken)
        try container.encodeIfPresent(phoneChangeSentAt, forKey: .phoneChangeSentAt)
        try container.encodeIfPresent(confirmedAt, forKey: .confirmedAt)
        try container.encodeIfPresent(emailChangeTokenCurrent, forKey: .emailChangeTokenCurrent)
        try container.encodeIfPresent(emailChangeConfirmStatus, forKey: .emailChangeConfirmStatus)
        try container.encodeIfPresent(bannedUntil, forKey: .bannedUntil)
        try container.encodeIfPresent(reauthenticationToken, forKey: .reauthenticationToken)
        try container.encodeIfPresent(reauthenticationSentAt, forKey: .reauthenticationSentAt)
        try container.encodeIfPresent(isSsoUser, forKey: .isSsoUser)
        try container.encodeIfPresent(deletedAt, forKey: .deletedAt)
        try container.encodeIfPresent(isAnonymous, forKey: .isAnonymous)
        try container.encodeIfPresent(createdAt, forKey: .createdAt)
        try container.encodeIfPresent(updatedAt, forKey: .updatedAt)
        
        // Codificar achievements como Data
        if let achievements = achievements {
            let achievementsData = try JSONSerialization.data(withJSONObject: achievements)
            try container.encode(achievementsData, forKey: .achievements)
        }
    }
    
    static func == (lhs: AppUser, rhs: AppUser) -> Bool {
        return lhs.id == rhs.id
    }
    
    // Constructor simplificado para uso en la app
    init(id: String, email: String, name: String, handicap: Double? = nil, location: String? = nil, 
         profileImageUrl: String? = nil, gender: String? = nil, tournamentsPlayed: Int? = nil, 
         quickMatchesPlayed: Int? = nil, achievements: [String: Any]? = nil, phone: String? = nil) {
        self.id = id
        self.email = email
        self.name = name
        self.handicap = handicap
        self.location = location
        self.profileImageUrl = profileImageUrl
        self.gender = gender
        self.tournamentsPlayed = tournamentsPlayed
        self.quickMatchesPlayed = quickMatchesPlayed
        self.achievements = achievements
        self.phone = phone
        self.role = nil
        self.aud = nil
        self.encryptedPassword = nil
        self.emailConfirmedAt = nil
        self.invitedAt = nil
        self.confirmationToken = nil
        self.confirmationSentAt = nil
        self.recoveryToken = nil
        self.recoverySentAt = nil
        self.emailChangeTokenNew = nil
        self.emailChange = nil
        self.emailChangeSentAt = nil
        self.lastSignInAt = nil
        self.rawAppMetaData = nil
        self.rawUserMetaData = nil
        self.isSuperAdmin = nil
        self.phoneConfirmedAt = nil
        self.phoneChange = nil
        self.phoneChangeToken = nil
        self.phoneChangeSentAt = nil
        self.confirmedAt = nil
        self.emailChangeTokenCurrent = nil
        self.emailChangeConfirmStatus = nil
        self.bannedUntil = nil
        self.reauthenticationToken = nil
        self.reauthenticationSentAt = nil
        self.isSsoUser = nil
        self.deletedAt = nil
        self.isAnonymous = nil
        self.createdAt = nil
        self.updatedAt = nil
    }
}
    
   
