import SwiftUI

struct HomeworkRowView: View {
    @ObservedObject var item: HomeworkItem
    let markDoneAction: () -> Void
    let editAction: () -> Void

    var body: some View {
        let dueStatus = makeDueStatus()

        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 7) {
                    Text(item.title)
                        .font(.headline)
                        .strikethrough(item.isDone)
                        .foregroundStyle(item.isDone ? .secondary : .primary)
                        .lineLimit(2)

                    Label(dueDateText, systemImage: "calendar")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)

                    Label(dueStatus.text, systemImage: dueStatus.iconName)
                        .font(.caption.weight(.bold))
                        .foregroundStyle(dueStatus.color)
                        .padding(.horizontal, 9)
                        .padding(.vertical, 5)
                        .background(
                            dueStatus.color.opacity(0.13),
                            in: Capsule()
                        )
                }

                Spacer(minLength: 12)

                VStack(alignment: .trailing, spacing: 8) {
                    Button("Edit") {
                        editAction()
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.bordered)

                    Button(item.isDone ? "Done" : "Mark as Done") {
                        markDoneAction()
                    }
                    .font(.caption.weight(.semibold))
                    .buttonStyle(.bordered)
                    .disabled(item.isDone)
                }
            }

            if !item.notes.isEmpty {
                Text(item.notes)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .strikethrough(item.isDone)
            }
        }
        .padding(.vertical, 8)
        .opacity(item.isDone ? 0.62 : 1)
        .accessibilityElement(children: .combine)
    }

    private var dueDateText: String {
        guard let dueDate = item.dueDate else {
            return "No due date"
        }

        return dueDate.formatted(date: .abbreviated, time: .omitted)
    }

    private func makeDueStatus() -> DueStatus {
        guard !item.isDone else {
            return DueStatus(text: "Done", color: .green, iconName: "checkmark.circle.fill")
        }

        guard let dueDate = item.dueDate else {
            return DueStatus(text: "No due date", color: .secondary, iconName: "minus.circle.fill")
        }

        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let dueDay = calendar.startOfDay(for: dueDate)
        let dayDifference = calendar.dateComponents([.day], from: today, to: dueDay).day ?? 0

        if dayDifference < 0 {
            let lateDays = abs(dayDifference)
            return DueStatus(
                text: lateDays == 1 ? "Late by 1 day" : "Late by \(lateDays) days",
                color: .red,
                iconName: "exclamationmark.circle.fill"
            )
        }

        if dayDifference == 0 {
            return DueStatus(text: "Due today", color: .orange, iconName: "clock.fill")
        }

        if dayDifference <= 3 {
            return DueStatus(
                text: dayDifference == 1 ? "1 day left" : "\(dayDifference) days left",
                color: .orange,
                iconName: "clock.fill"
            )
        }

        return DueStatus(text: "\(dayDifference) days left", color: .green, iconName: "checkmark.circle.fill")
    }
}

private struct DueStatus {
    let text: String
    let color: Color
    let iconName: String
}
