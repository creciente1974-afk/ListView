//
//  ContentView.swift
//  ListView
//
//  Created by tsuda kazumi on 2025/11/02.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        FirstView() // First viewを表示
        //SecondView()
    }
}

struct FirstView: View {
    // "TasksDataというキーでUserDefaultsに保存されたものを監視"
    @AppStorage("TasksData") private var tasksData = Data()
    
    // タスクを入れておくための配列
    @State var tasksArray: [Task] = []
    //画面生成時にtasksDataをデコードした値をtasksArrayに入れる
    init(){
        if let decodedTasks = try? JSONDecoder().decode([Task].self, from: tasksData) {
            _tasksArray = State(initialValue: decodedTasks)
            print(tasksArray)
        }
    }
    
    
    var body: some View {
        NavigationStack { //画面の管理などに使用する
            
            //"Add New Task をタップするとSecoudViewへ遷移するようにリンク設定"
            NavigationLink {
                SecondView(tasksArray: $tasksArray)
                    .navigationTitle(Text("Add Task"))
            } label: {
                Text("Add New Task")
                    .font(.system(size: 20, weight: .bold))
                    .padding()
                
            }
            
            
            
            List {
                //  tasksArrayの中身をリストの表示
                ForEach(tasksArray) { task in
                    Text(task.taskItem)
                }
                
                .onMove { from, to in
                    //リストを並べ替えたときに実行する処理
                    replaceRow(from, to)
                }
                
                
            }
            //ナビゲーションバーに編集ボタンを追加
            .toolbar(content: {
                EditButton()
            })
            
            .navigationTitle("Task List") // ナビゲーションのタイトル
        }
        .padding()
    }
    //並び替え処理と並び替え後の保存
    func replaceRow(_ from: IndexSet,_ to: Int){
        tasksArray.move(fromOffsets: from, toOffset: to) //配列内での並び替え
        if let encodeArray = try? JSONEncoder().encode(tasksArray) {
            tasksData = encodeArray //エンコードできたらAppStorageに渡す（保存・更新）
            
        }
        
    }
}
    

//タスク追加画面の構造体
struct SecondView: View {
    //1つ前の画面に戻る為の変数dismissを定義
    @Environment(\.dismiss) private var dismiss
    
    //テキストフィールドに入力された文字を格納する変数
    @State private var task:String = ""
    
    //Taskの配列
    @Binding var tasksArray:[Task]
    
    var body: some View {
        
        //タスクを入力するフィールド
        TextField("Enter your task", text: $task)
            .textFieldStyle(.roundedBorder)
            .padding()
        
        //タスク追加ボタン
        Button {
            
            addTask(newTask: task) //入力されたタスクの追加・保存
            task = "" //テキストフィールドの初期化
            print(tasksArray) // tasks_arrayの中身をコンソールに出力
            
            
        } label: {
            Text("Add")
            
        }
        .buttonStyle(.borderedProminent)
        .tint(.green)
        .padding()
        
        Spacer()
    }
    func addTask(newTask: String){
        //テキストフィールドが空白ではない時だけ処理
        if !newTask.isEmpty{
            let task = Task(taskItem: newTask) //Taskインスタンス化
            var array = tasksArray // 一次的な配列arrayにtasksArrayを渡す
            array.append(task) // taskを配列arrayに追加
            
            //エンコードがうまくいったらUserDefaultsに保存
            if let encodedData = try? JSONEncoder().encode(array) {
                UserDefaults.standard.setValue(encodedData, forKey:"TasksData")
                tasksArray = array // 最新のTaskを配列をtasksArrayに反映
                dismiss() // 前の画面に戻る
            }
        }
    }
}


#Preview ("SecondView"){
   // SecondView()
}

#Preview ("FirstView"){
    FirstView()
}

#Preview {
    ContentView()
}
