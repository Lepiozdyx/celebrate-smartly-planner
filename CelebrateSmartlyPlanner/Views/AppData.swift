import Foundation
import SwiftData

@Model
class EventData
{
    var title: String
    var date: Date

    var isPast: Bool
    {
        date < Date()
    }

    @Relationship(deleteRule: .cascade)
    var guests: [GuestData] = []
    @Relationship(deleteRule: .cascade)
    var budgetItems: [BudgetData] = []
    @Relationship(deleteRule: .cascade)
    var checklistCategories: [ChecklistCategoryData] = []
    
    init(title: String, date: Date)
    {
        self.title = title
        self.date = date
    }
}

@Model
class GuestData
{
    var title: String
    var amount: Int
    var type: GuestType
    var confirmationStatus: ConfirmationStatus
    
    init(title: String, amount: Int, type: GuestType, confirmationStatus: ConfirmationStatus)
    {
        self.title = title
        self.amount = amount
        self.type = type
        self.confirmationStatus = confirmationStatus
    }
}

enum ConfirmationStatus: Codable, CaseIterable
{
    case Invited
    case Confirmed
    case Declined
}

enum GuestType: Codable, CaseIterable
{
    case Null
    case Family
    case Friends
    case Colleagues
}

@Model
class BudgetData
{
    var title: String
    var limit: Int
    var paid: Int
    var colorID: Int
    
    init(title: String, limit: Int, paid: Int, colorID: Int)
    {
        self.title = title
        self.limit = limit
        self.paid = paid
        self.colorID = colorID
    }
}

@Model
class ChecklistCategoryData
{
    var type: ChecklistType
    @Relationship(deleteRule: .cascade)
    var items: [ChecklistItemData] = []
    
    init(type: ChecklistType)
    {
        self.type = type
    }
}

@Model
class ChecklistItemData
{
    var title: String
    var isCompleted: Bool
    
    init(title: String, isCompleted: Bool = false)
    {
        self.title = title
        self.isCompleted = isCompleted
    }
}

enum ChecklistType: Codable, CaseIterable
{
    case Null
    case Invitations
    case Venue
    case FoodsAndDrinks
    case PhotoAndVideo
    case Music
    case Transport
    case Decoration
}

// MARK: - BudgetChart protocol (allows BudgetChart to work with both BudgetData and BudgetDraft)

protocol BudgetChartItem
{
    var limit: Int { get }
    var colorID: Int { get }
}

extension BudgetData: BudgetChartItem {}

// MARK: - Draft types (plain value types used during editing; converted to @Model only on save)

struct GuestDraft: Identifiable
{
    var id = UUID()
    var modelID: PersistentIdentifier?
    var title: String = ""
    var amount: Int = 1
    var type: GuestType = .Null
    var confirmationStatus: ConfirmationStatus = .Invited

    static func from(_ model: GuestData) -> GuestDraft
    {
        GuestDraft(id: UUID(), modelID: model.persistentModelID, title: model.title, amount: model.amount, type: model.type, confirmationStatus: model.confirmationStatus)
    }

    func apply(to model: GuestData)
    {
        model.title = title
        model.amount = amount
        model.type = type
        model.confirmationStatus = confirmationStatus
    }
}

struct BudgetDraft: Identifiable, BudgetChartItem
{
    var id = UUID()
    var modelID: PersistentIdentifier?
    var title: String = ""
    var limit: Int = 0
    var paid: Int = 0
    var colorID: Int = 0

    static func from(_ model: BudgetData) -> BudgetDraft
    {
        BudgetDraft(id: UUID(), modelID: model.persistentModelID, title: model.title, limit: model.limit, paid: model.paid, colorID: model.colorID)
    }

    func apply(to model: BudgetData)
    {
        model.title = title
        model.limit = limit
        model.paid = paid
        model.colorID = colorID
    }
}

struct ChecklistItemDraft: Identifiable
{
    var id = UUID()
    var modelID: PersistentIdentifier?
    var title: String = ""
    var isCompleted: Bool = false

    static func from(_ model: ChecklistItemData) -> ChecklistItemDraft
    {
        ChecklistItemDraft(id: UUID(), modelID: model.persistentModelID, title: model.title, isCompleted: model.isCompleted)
    }

    func apply(to model: ChecklistItemData)
    {
        model.title = title
        model.isCompleted = isCompleted
    }
}

struct ChecklistCategoryDraft: Identifiable
{
    var id = UUID()
    var modelID: PersistentIdentifier?
    var type: ChecklistType = .Null
    var items: [ChecklistItemDraft] = []

    static func from(_ model: ChecklistCategoryData) -> ChecklistCategoryDraft
    {
        ChecklistCategoryDraft(id: UUID(), modelID: model.persistentModelID, type: model.type, items: model.items.map { ChecklistItemDraft.from($0) })
    }
}
