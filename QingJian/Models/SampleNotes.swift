import Foundation

/// Seed content mirroring the approved design mockup.
enum SampleNotes {
    static func make() -> [Note] {
        [
            Note(
                title: "周末的山间徒步",
                category: "灵感",
                isPinned: true,
                createdAt: NoteDate.make(month: 12, day: 31, hour: 9, minute: 24),
                blocks: [
                    NoteBlock(
                        kind: .paragraph,
                        text: "清晨六点出发，雾气还没散。山路很安静，只听得见自己的脚步声和远处的溪水。"
                    ),
                    NoteBlock(
                        kind: .paragraph,
                        text: "走到半山腰时，*阳光正好穿过松林*，一束一束落在石阶上，像有人把整座山轻轻点亮了。"
                    ),
                    NoteBlock(
                        kind: .todos,
                        items: [
                            TodoItem(text: "带保温杯和热水", isDone: true),
                            TodoItem(text: "穿防滑的登山鞋", isDone: true),
                            TodoItem(text: "下山后在村口吃一碗热汤面", isDone: false)
                        ]
                    ),
                    NoteBlock(kind: .quote, text: "走得慢一点，才听得见风穿过松林的声音。")
                ]
            ),
            Note(
                title: "关于「慢下来」的三条笔记",
                category: "灵感",
                createdAt: NoteDate.make(month: 12, day: 29, hour: 21, minute: 10),
                blocks: [
                    NoteBlock(
                        kind: .paragraph,
                        text: "最近总觉得自己在赶路，却忘了要去哪里。试着给自己定三条小规矩："
                    ),
                    NoteBlock(
                        kind: .todos,
                        items: [
                            TodoItem(text: "睡前把手机放在另一个房间", isDone: true),
                            TodoItem(text: "吃饭的时候不看屏幕", isDone: false),
                            TodoItem(text: "每天留半小时，什么都不做", isDone: false)
                        ]
                    ),
                    NoteBlock(kind: .quote, text: "慢一点，不是浪费时间，是把时间还给自己。")
                ]
            ),
            Note(
                title: "Q1 产品规划要点",
                category: "工作",
                createdAt: NoteDate.make(month: 12, day: 28, hour: 15, minute: 40),
                blocks: [
                    NoteBlock(
                        kind: .paragraph,
                        text: "Q1 的重点只有一件事：把笔记同步做稳，再把*双向链接*的体验打磨顺滑。"
                    ),
                    NoteBlock(
                        kind: .todos,
                        items: [
                            TodoItem(text: "同步方案评审", isDone: true),
                            TodoItem(text: "双向链接原型", isDone: true),
                            TodoItem(text: "内测名单与反馈表", isDone: false)
                        ]
                    ),
                    NoteBlock(kind: .quote, text: "少做一点，做透一点。")
                ]
            ),
            Note(
                title: "冬日书单",
                category: "生活",
                createdAt: NoteDate.make(month: 12, day: 26, hour: 20, minute: 5),
                blocks: [
                    NoteBlock(
                        kind: .paragraph,
                        text: "这个冬天想读得慢一些，每读完一本，就在笔记里留一句摘抄。"
                    ),
                    NoteBlock(
                        kind: .todos,
                        items: [
                            TodoItem(text: "《山茶文具店》", isDone: true),
                            TodoItem(text: "《夜晚的潜水艇》", isDone: false),
                            TodoItem(text: "《瓦尔登湖》", isDone: false)
                        ]
                    ),
                    NoteBlock(kind: .quote, text: "冬天适合读书，也适合把日子过得慢一点。")
                ]
            ),
            Note(
                title: "周末早午餐清单",
                category: "生活",
                createdAt: NoteDate.make(month: 12, day: 24, hour: 10, minute: 32),
                blocks: [
                    NoteBlock(
                        kind: .paragraph,
                        text: "周六的早午餐不需要太复杂，冰箱里有什么就用什么。"
                    ),
                    NoteBlock(
                        kind: .todos,
                        items: [
                            TodoItem(text: "买牛油果和吐司", isDone: false),
                            TodoItem(text: "煮一壶柑橘气泡水", isDone: false)
                        ]
                    ),
                    NoteBlock(kind: .quote, text: "好好吃饭，是周末的第一件正事。")
                ]
            )
        ]
    }
}
