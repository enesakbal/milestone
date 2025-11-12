//
//  Todo.swift
//  milestone
//
//  Created by Enes Akbal on 12.11.2025.
//

import Foundation


struct Todo {
    
    let id: UUID;
    var title: String?;
    var description: String?;
    var priority: Priority?;
    var isCompleted: Bool;
    let createdAt: Date;
    
    
    init(title: String? = nil, description: String? = nil, priority: Priority? = nil, isCompleted: Bool) {
        self.id = UUID.init()
        self.title = title
        self.description = description
        self.priority = priority
        self.isCompleted = isCompleted
        self.createdAt = Date.now
    }
}
