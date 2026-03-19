import Foundation
import SwiftUI

class Utils {

    static let dateFormatter: DateFormatter =
    {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter
    }()

    static let numberFormatter: NumberFormatter =
    {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.groupingSeparator = ","
        formatter.maximumFractionDigits = 0
        return formatter
    }()

    static func checklistTypeToString(_ type: ChecklistType) -> String
    {
        switch type
        {
        case .Null:
            return ""
        case .Invitations:
            return "Invitations"
        case .Venue:
            return "Venue"
        case .FoodsAndDrinks:
            return "Foods & Drinks"
        case .PhotoAndVideo:
            return "Photo / Video"
        case .Music:
            return "Music"
        case .Transport:
            return "Transport"
        case .Decoration:
            return "Decoration"
        }
    }

    static func guestTypeToString(_ type: GuestType) -> String
    {
        switch type
        {
        case .Null:
            return ""
        case .Family:
            return "Family"
        case .Friends:
            return "Friends"
        case .Colleagues:
            return "Colleagues"
        }
    }

    static func GuestTypeToColor(_ type: GuestType) -> Color
    {
        switch type
        {
        case .Null:
            return .clear
        case .Family:
            return .uiBlue
        case .Friends:
            return .uiYellow
        case .Colleagues:
            return .uiRed
        }
    }

    static func ConfirmationStatusToColor(_ status: ConfirmationStatus) -> Color
    {
        switch status
        {
        case .Invited:
            return .white
        case .Confirmed:
            return .uiGreen
        case .Declined:
            return .uiRed
        }
    }

    static func ConfirmationStatusToString(_ status: ConfirmationStatus) -> String
    {
        switch status
        {
        case .Invited:
            return "📩 Invited"
        case .Confirmed:
            return "✅ Confirmed"
        case .Declined:
            return "❌ Declined"
        }
    }

    static func filterStringForNumbers(_ input: String) -> String
    {
        let filtered = input.filter { "0123456789".contains($0) }
        return String(filtered)
    }

    static func BudgetColorByID(_ id: Int) -> Color
    {
        let colors: [Color] = [.budgetColor0, .budgetColor1, .budgetColor2, .budgetColor3, .budgetColor4, .budgetColor5, .budgetColor6, .budgetColor7, .budgetColor8, .budgetColor9, .budgetColor10, .budgetColor11]
        return colors[id % colors.count]
    }
}
