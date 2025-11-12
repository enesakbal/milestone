//
//  TodoListView.swift
//  milestone
//
//  Created by Enes Akbal on 12.11.2025.
//

import SwiftUI

// MARK: - Views
// Flutter'daki StatelessWidget gibi - View'lar sadece UI render ediyor

struct TodoListView: View {
    // @StateObject = Flutter'daki ChangeNotifierProvider gibi
    // ViewModel'i oluşturup lifecycle'ı yönetiyor
    @StateObject private var viewModel = TodoViewModel()
    @State private var newTodoTitle = ""
    @State private var showingAddSheet = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Filter Segmented Control
                Picker("Filter", selection: $viewModel.filterOption) {
                    Text("All (\(viewModel.todos.count))").tag(FilterOptions.all)
                    Text("Active (\(viewModel.activeCount))").tag(FilterOptions.active)
                    Text("Done (\(viewModel.completedCount))").tag(FilterOptions.completed)
                }
                .pickerStyle(.navigationLink)
                .padding()
                
                // Todo List
                if viewModel.filteredTodos.isEmpty {
                    EmptyStateView(filterOption: viewModel.filterOption)
                } else {
                    List {
                        ForEach(viewModel.filteredTodos, id: \.id) { todo in
                            TodoRowView(todo: todo, viewModel: viewModel)
                        }
                        .onDelete { indexSet in
                            indexSet.forEach { index in
                                viewModel.removeTodoFromID(viewModel.todos[index].id)
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
                
                // Bottom Stats Bar
                if !viewModel.todos.isEmpty {
                    StatsBar(viewModel: viewModel)
                }
            }
            .navigationTitle("My Todos")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingAddSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                    }
                }
            }
            .sheet(isPresented: $showingAddSheet) {
                AddTodoSheet(viewModel: viewModel)
            }
        }
    }
}

// MARK: - Subviews (Component'ler)

struct TodoRowView: View {
    let todo: Todo
    @ObservedObject var viewModel: TodoViewModel
    @State private var isEditing = false
    @State private var editedTitle = ""
    
    var body: some View {
        HStack(spacing: 12) {
            // Checkbox
            Button {
                viewModel.toggleTodo(todo)
            } label: {
                Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundColor(todo.isCompleted ? .green : .gray)
            }
            .buttonStyle(.plain)
            
            if isEditing {
                TextField("Todo title", text: $editedTitle)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit {
                        if !editedTitle.isEmpty {
                            viewModel.updateTodo(todo, newTitle: editedTitle)
                        }
                        isEditing = false
                    }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(todo.title ?? "nil")
                        .font(.body)
                        .strikethrough(todo.isCompleted)
                        .foregroundColor(todo.isCompleted ? .gray : .primary)
                    
                    Text(todo.createdAt, style: .date)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            if !isEditing {
                Button {
                    editedTitle = todo.title ?? "nil"
                    isEditing = true
                } label: {
                    Image(systemName: "pencil")
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.vertical, 4)
    }
}

struct AddTodoSheet: View {
    @ObservedObject var viewModel: TodoViewModel
    @Environment(\.dismiss) var dismiss
    @State private var todoTitle = ""
    @FocusState private var isFocused: Bool
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                TextField("What needs to be done?", text: $todoTitle)
                    .textFieldStyle(.roundedBorder)
                    .font(.title3)
                    .padding()
                    .focused($isFocused)
                
                Spacer()
            }
            .navigationTitle("New Todo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        if !todoTitle.trimmingCharacters(in: .whitespaces).isEmpty {
                            viewModel.addTodo(title: todoTitle, description: "nil")
                            dismiss()
                        }
                    }
                    .fontWeight(.semibold)
                    .disabled(todoTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onAppear {
                isFocused = true
            }
        }
    }
}

struct EmptyStateView: View {
    let filterOption: FilterOptions
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: iconName)
                .font(.system(size: 60))
                .foregroundColor(.gray.opacity(0.5))
            
            Text(message)
                .font(.title3)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var iconName: String {
        switch filterOption {
        case .all: return "tray"
        case .active: return "checkmark.circle"
        case .completed: return "checkmark.circle.fill"
        }
    }
    
    private var message: String {
        switch filterOption {
        case .all: return "No todos yet\nTap + to create one"
        case .active: return "No active todos"
        case .completed: return "No completed todos"
        }
    }
}

struct StatsBar: View {
    @ObservedObject var viewModel: TodoViewModel
    
    var body: some View {
        HStack {
            Text("\(viewModel.activeCount) active")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            if viewModel.completedCount > 0 {
                Button {
                    viewModel.deleteCompleted()
                } label: {
                    Text("Clear completed")
                        .font(.subheadline)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
    }
}
