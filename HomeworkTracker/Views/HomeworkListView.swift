import CoreData
import SwiftUI

struct HomeworkListView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \HomeworkItem.createdAt, ascending: false)],
        animation: .default
    )
    private var homeworkItems: FetchedResults<HomeworkItem>

    @StateObject private var viewModel = HomeworkListViewModel()
    @State private var editingItem: HomeworkItem?

    private var sortedItems: [HomeworkItem] {
        viewModel.sorted(Array(homeworkItems))
    }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                header

                if sortedItems.isEmpty {
                    ContentUnavailableView(
                        "No Homework",
                        systemImage: "book.closed",
                        description: Text("Tap plus to add homework.")
                    )
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(sortedItems) { item in
                            HomeworkRowView(
                                item: item,
                                markDoneAction: {
                                    markAsDone(item)
                                },
                                editAction: {
                                    editingItem = item
                                }
                            )
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    delete(item)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                            .swipeActions(edge: .leading, allowsFullSwipe: true) {
                                Button {
                                    editingItem = item
                                } label: {
                                    Label("Edit", systemImage: "pencil")
                                }
                                .tint(.blue)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 18)
            .background(Color(.systemGroupedBackground).ignoresSafeArea())
            .sheet(item: $editingItem) { item in
                EditHomeworkView(item: item)
            }
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("Homework List")
                .font(.largeTitle.bold())
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer()

            Menu {
                ForEach(HomeworkSortOption.allCases) { option in
                    Button {
                        viewModel.sortOption = option
                    } label: {
                        if viewModel.sortOption == option {
                            Label(option.title, systemImage: "checkmark")
                        } else {
                            Text(option.title)
                        }
                    }
                }
            } label: {
                HStack(spacing: 6) {
                    Text("Sort By")
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.primary)
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8, style: .continuous))
            }
        }
    }

    private func markAsDone(_ item: HomeworkItem) {
        item.isDone = true
        saveChanges()
    }

    private func delete(_ item: HomeworkItem) {
        viewContext.delete(item)
        saveChanges()
    }

    private func delete(at offsets: IndexSet) {
        offsets
            .map { sortedItems[$0] }
            .forEach(viewContext.delete)
        saveChanges()
    }

    private func saveChanges() {
        do {
            try viewContext.save()
        } catch {
            assertionFailure("Failed to save CoreData changes: \(error.localizedDescription)")
        }
    }
}
