import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TodoViewModel()
    @State private var newTitle = ""
    @State private var selectedIcon = "pencil"
    @State private var searchText = ""
    @State private var selectedTodo: Todo?
    @State private var editedTitle: String = ""
    @State private var editedIconName: String = "pencil"
    @State private var showingEditSheet = false
    @State private var recentlyDeleted: Todo?

    let availableIcons = ["pencil", "star", "flag", "bell", "bookmark", "calendar"]

    var filteredTodos: [Todo] {
        if searchText.isEmpty {
            return viewModel.todos
        } else {
            return viewModel.todos.filter {
                $0.title.lowercased().contains(searchText.lowercased())
            }
        }
    }

    // MARK: - Computed Stats
    var pendingCount: Int { viewModel.todos.filter { !$0.isCompleted }.count }
    var completedCount: Int { viewModel.todos.filter { $0.isCompleted }.count }

    var timeGreeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "GOOD MORNING"
        case 12..<17: return "GOOD AFTERNOON"
        case 17..<21: return "GOOD EVENING"
        default: return "GOOD NIGHT"
        }
    }

    var body: some View {
        NavigationView {
            ZStack(alignment: .bottom) {
                Color(.systemGroupedBackground).ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 0) {

                        // ── Hero Header ──────────────────────────────────
                        ZStack(alignment: .bottom) {
                            LinearGradient(
                                colors: [
                                    Color(red: 0.10, green: 0.10, blue: 0.18),
                                    Color(red: 0.09, green: 0.13, blue: 0.25),
                                    Color(red: 0.06, green: 0.20, blue: 0.38)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                            .ignoresSafeArea(edges: .top)

                            VStack(alignment: .leading, spacing: 16) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(timeGreeting)
                                            .font(.system(size: 11, weight: .semibold))
                                            .tracking(1.5)
                                            .foregroundColor(.white.opacity(0.45))
                                        Text("My Tasks")
                                            .font(.system(size: 28, weight: .bold))
                                            .foregroundColor(.white)
                                    }
                                    Spacer()
                                    ZStack {
                                        Circle()
                                            .fill(.white.opacity(0.12))
                                            .frame(width: 42, height: 42)
                                        Image(systemName: "bolt.fill")
                                            .font(.system(size: 16, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                }

                                // Stats Row
                                HStack(spacing: 12) {
                                    statBadge(count: pendingCount, label: "PENDING", accent: .white.opacity(0.15), textColor: .white)
                                    statBadge(count: completedCount, label: "DONE", accent: Color.green.opacity(0.22), textColor: Color(red: 0.39, green: 0.91, blue: 0.60))
                                }

                                // Search Bar
                                HStack(spacing: 8) {
                                    Image(systemName: "magnifyingglass")
                                        .foregroundColor(.white.opacity(0.4))
                                        .font(.system(size: 14))
                                    TextField("Search tasks...", text: $searchText)
                                        .foregroundColor(.white)
                                        .font(.system(size: 14))
                                        .tint(.white)
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 11)
                                .background(.white.opacity(0.10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 14)
                                        .strokeBorder(.white.opacity(0.15), lineWidth: 0.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                            .padding(.horizontal, 20)
                            .padding(.top, 16)
                            .padding(.bottom, 24)
                        }

                        // ── Add Task Row ─────────────────────────────────
                        HStack(spacing: 10) {
                            Menu {
                                ForEach(availableIcons, id: \.self) { icon in
                                    Button {
                                        selectedIcon = icon
                                    } label: {
                                        Label(icon.capitalized, systemImage: icon)
                                    }
                                }
                            } label: {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color(.systemIndigo).opacity(0.12))
                                        .frame(width: 36, height: 36)
                                    Image(systemName: selectedIcon)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundColor(.indigo)
                                }
                            }

                            TextField("Add a new task...", text: $newTitle)
                                .font(.system(size: 14))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 10)
                                .background(Color(.systemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(Color(.separator).opacity(0.4), lineWidth: 0.5)
                                )

                            Button {
                                guard !newTitle.isEmpty else { return }
                                let title = newTitle
                                let icon = selectedIcon
                                newTitle = ""
                                viewModel.addTodo(title: title, iconName: icon) { newTodo in
                                    selectedTodo = newTodo
                                    editedTitle = newTodo.title
                                    editedIconName = newTodo.iconName ?? "pencil"
                                    showingEditSheet = true
                                }
                            } label: {
                                Text("Add")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                    .background(Color.blue)
                                    .clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(Color(.systemGroupedBackground))

                        // ── Task Sections ────────────────────────────────
                        VStack(spacing: 20) {
                            taskSection(
                                title: "ACTIVE",
                                todos: filteredTodos.filter { !$0.isCompleted }
                            )
                            taskSection(
                                title: "COMPLETED",
                                todos: filteredTodos.filter { $0.isCompleted }
                            )
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 4)
                        .padding(.bottom, 110)
                    }
                }

                // ── Bottom: Undo + Dashboard ─────────────────────────
                VStack(spacing: 8) {
                    if let deleted = recentlyDeleted {
                        Button {
                            viewModel.undoDelete(todo: deleted)
                            recentlyDeleted = nil
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.uturn.backward")
                                    .font(.system(size: 13, weight: .semibold))
                                Text("Undo Delete")
                                    .font(.system(size: 14, weight: .semibold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(Color.orange)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }

                    NavigationLink(destination: DashbboardView(todos: viewModel.todos)) {
                        HStack(spacing: 8) {
                            Image(systemName: "chart.bar.fill")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Dashboard")
                                .font(.system(size: 15, weight: .semibold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 15)
                        .background(
                            LinearGradient(
                                colors: [Color.blue, Color.indigo],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .shadow(color: Color.blue.opacity(0.35), radius: 12, x: 0, y: 4)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
                .background(
                    Color(.systemGroupedBackground)
                        .opacity(0.95)
                        .ignoresSafeArea()
                )
            }
            .navigationBarHidden(true)
            .sheet(isPresented: $showingEditSheet) {
                EditTodoSheetWrapper(
                    selectedTodo: $selectedTodo,
                    editedTitle: $editedTitle,
                    editedIconName: $editedIconName
                ) { newTitle, newIcon in
                    if let todo = selectedTodo {
                        viewModel.updateTodoTitleAndIcon(todo: todo, newTitle: newTitle, iconName: newIcon)
                    }
                }
            }
        }
    }

    // MARK: - Sub-views

    @ViewBuilder
    func statBadge(count: Int, label: String, accent: Color, textColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .semibold))
                .tracking(1)
                .foregroundColor(textColor.opacity(0.6))
            Text("\(count)")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(textColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(accent)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(.white.opacity(0.12), lineWidth: 0.5)
        )
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    @ViewBuilder
    func taskSection(title: String, todos: [Todo]) -> some View {
        if !todos.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .tracking(1.2)
                    .foregroundColor(Color(.secondaryLabel))
                    .padding(.leading, 4)

                VStack(spacing: 8) {
                    ForEach(todos) { todo in
                        taskRow(todo: todo)
                            .swipeActions {
                                Button(role: .destructive) {
                                    recentlyDeleted = todo
                                    viewModel.deleteTodo(todo: todo)
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                                        if recentlyDeleted?.id == todo.id {
                                            recentlyDeleted = nil
                                        }
                                    }
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            }
        }
    }

    func taskRow(todo: Todo) -> some View {
        HStack(spacing: 12) {
            // Icon badge
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(todo.isCompleted ? Color.green.opacity(0.12) : Color.indigo.opacity(0.10))
                    .frame(width: 36, height: 36)
                Image(systemName: todo.iconName ?? "pencil")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(todo.isCompleted ? .green : .indigo)
            }

            // ✅ Fixed Checkbox
            ZStack {
                Circle()
                    .strokeBorder(
                        todo.isCompleted ? Color.clear : Color.indigo,
                        lineWidth: 2
                    )
                    .background(
                        Circle().fill(todo.isCompleted ? Color.indigo : Color.clear)
                    )
                    .frame(width: 24, height: 24)

                if todo.isCompleted {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.white)
                }
            }
            .onTapGesture {
                viewModel.toggleCompletion(todo: todo)
            }

            Text(todo.title)
                .font(.system(size: 15))
                .strikethrough(todo.isCompleted)
                .foregroundColor(todo.isCompleted ? Color(.tertiaryLabel) : Color(.label))
                .onTapGesture {
                    selectedTodo = todo
                    editedTitle = todo.title
                    editedIconName = todo.iconName ?? "pencil"
                    showingEditSheet = true
                }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(Color(.tertiaryLabel))
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Color(.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}
