//
//  ContentView.swift
//  ToDoList
//
//  Created by user251348 on 11/25/24.
//

import SwiftUI

var idx: Int = 6

enum Status: String {
    case waiting = "waiting"
    case in_progress = "in progress"
    case finished = "finished"
}

struct Task : Hashable, Identifiable {
    let id = UUID()
    var title: String
    var status: Status
}

struct ContentView: View {
    @State var tasks = [
        Task(title: "task_1", status: .waiting),
        Task(title: "task_2", status: .waiting),
        Task(title: "task_3", status: .waiting),
        Task(title: "task_4", status: .waiting),
        Task(title: "task_5", status: .waiting)
    ]

    func addTask() {
        let name : String = "task_" + String(idx + 1)
        idx += 1
        tasks.append(Task(title: name, status: .waiting))
    }
    
    func deleteTask(task: Task) {
        tasks.removeAll(where: {$0.id == task.id})
    }
    
    var body: some View {
        VStack() {
            Text("TO DO LIST")
                .font(.title)
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
            NavigationView() {
                VStack() {
                    List($tasks) { $task in
                        NavigationLink(destination: ElementView(task: $task)) {
                            HStack() {
                                Text(task.title)
                                    .multilineTextAlignment(.leading)
                                Text("status: " + task.status.rawValue)
                                    .multilineTextAlignment(.trailing)
                            }
                        }
                        .swipeActions(edge: .leading,
                                      allowsFullSwipe: true) {
                            Button(role: .destructive, action:{deleteTask(task: task)},label: {
                                Label("Delete", systemImage: "trash")
                            })
                            .tint(.red)
                        }
                    }
                    Button("add new task", action: addTask)
                }
            }
        }
    }
}

struct ElementView: View {
    
    @Binding var task : Task
    
    var body: some View {
        VStack() {
            TextField("", text: $task.title)
                .padding()
                .font(.title)
                .textFieldStyle(RoundedBorderTextFieldStyle())
            Image("img")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 250)
            HStack() {
                Text("task status:")
                Picker("task status", selection: $task.status) {
                    Text("waiting").tag(Status.waiting)
                    Text("in progress").tag(Status.in_progress)
                    Text("finished").tag(Status.finished)
                }.pickerStyle(MenuPickerStyle())
            }
        }
    }
}

#Preview {
    ContentView()
}
