//
//  TodoViewModel.swift
//  milestone
//
//  Created by Enes Akbal on 12.11.2025.
//

import Foundation


class TodoViewModel: ObservableObject{
    
    @Published var todos: [Todo] = []
    @Published var filterOption: FilterOptions = .all
    
    var completedCount: Int {
        todos.filter({ $0.isCompleted }).count
      }
    
    var activeCount: Int {
        todos.filter({ !($0.isCompleted )}).count
      }
    
    var filteredTodos: [Todo] {
        switch filterOption {
        case .all:
            todos;
        case .active:
            todos.filter({($0.isCompleted) == false})
        case .completed:
            todos.filter({($0.isCompleted) == true})
        }
    }
    
    
    
    func addTodo(title:String?, description: String?, priority: Priority? = Priority.low) {
        let newTodo = Todo(
            title: title,
            description: description,
            priority: priority,
            isCompleted: false
        )
        
        self.todos.append(newTodo)
    }
    
    func removeTodoFromIndexSet(_ id: IndexSet)  {
        self.todos.remove(atOffsets: id)
    }
    
    func removeTodoFromID(_ id: UUID)  {
        self.todos.removeAll {$0.id == id}
    }
    
    
    func toggleTodo(_ todo: Todo) {
         if let index = todos.firstIndex(where: { $0.id == todo.id }) {
             guard todo.id == todos[index].id else {return;}
             todos[index].isCompleted.toggle()
         }
     }
    
    func updateTodo(_ todo: Todo, newTitle: String) {
         if let index = todos.firstIndex(where: { $0.id == todo.id }) {
             todos[index].title = newTitle
         }
     }
     
     func deleteCompleted() {
         todos.removeAll { $0.isCompleted }
     }
     
}
