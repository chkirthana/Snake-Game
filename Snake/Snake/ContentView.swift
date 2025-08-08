import SwiftUI
import Combine

struct ContentView: View {
    enum Direction {
        case up, down, left, right
    }

    let numRows = 20
    let numCols = 20

    @State private var snake: [(Int, Int)] = []
    @State private var food: (Int, Int) = (0, 0)
    @State private var poisonBlocks: [(Int, Int)] = []
    @State private var direction: Direction = .right
    @State private var gameOver = false
    @State private var score = 0

    let timer = Timer.publish(every: 0.2, on: .main, in: .common).autoconnect()

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack {
                Text("Score: \(score)")
                    .foregroundColor(.white)
                    .font(.system(size: 32, weight: .bold))

                GeometryReader { geometry in
                    let cellSize = min(geometry.size.width / CGFloat(numCols),
                                       geometry.size.height / CGFloat(numRows))

                    VStack(spacing: 0) {
                        ForEach(0..<numRows, id: \.self) { row in
                            HStack(spacing: 0) {
                                ForEach(0..<numCols, id: \.self) { col in
                                    let pos = (row, col)

                                    Rectangle()
                                        .foregroundColor(colorForCell(at: pos))
                                        .frame(width: cellSize, height: cellSize)
                                        .border(Color.gray.opacity(0.3), width: 0.5)
                                }
                            }
                        }
                    }
                }
                .aspectRatio(1, contentMode: .fit)
                .gesture(
                    DragGesture()
                        .onEnded { value in
                            let horizontal = value.translation.width
                            let vertical = value.translation.height

                            if abs(horizontal) > abs(vertical) {
                                if horizontal > 0 && direction != .left {
                                    direction = .right
                                } else if horizontal < 0 && direction != .right {
                                    direction = .left
                                }
                            } else {
                                if vertical > 0 && direction != .up {
                                    direction = .down
                                } else if vertical < 0 && direction != .down {
                                    direction = .up
                                }
                            }
                        }
                )

                if gameOver {
                    Button("Restart") {
                        restartGame()
                    }
                    .padding()
                    .background(Color.white)
                    .foregroundColor(.black)
                    .cornerRadius(8)
                }
            }
            .padding()
        }
        .onAppear(perform: startGame)
        .onReceive(timer) { _ in
            if !gameOver {
                moveSnake()
            }
        }
    }

    func startGame() {
        snake = [(numRows / 2, numCols / 2)]
        direction = .right
        score = 0
        gameOver = false
        spawnFood()
        spawnPoison()
    }

    func restartGame() {
        startGame()
    }

    func spawnFood() {
        var newPos: (Int, Int)
        repeat {
            newPos = (Int.random(in: 0..<numRows), Int.random(in: 0..<numCols))
        } while snake.contains(where: { $0 == newPos }) || poisonBlocks.contains(where: { $0 == newPos })

        food = newPos
    }

    func spawnPoison() {
        poisonBlocks = []

        while poisonBlocks.count < 3 {
            let pos = (Int.random(in: 0..<numRows), Int.random(in: 0..<numCols))
            let isOnSnake = snake.contains(where: { $0 == pos })
            let isOnFood = (pos == food)
            let isDuplicate = poisonBlocks.contains(where: { $0 == pos })

            if !isOnSnake && !isOnFood && !isDuplicate {
                poisonBlocks.append(pos)
            }
        }
    }


    func moveSnake() {
        guard let head = snake.first else { return }
        var newHead = head

        switch direction {
        case .up:
            newHead = ((head.0 - 1 + numRows) % numRows, head.1)
        case .down:
            newHead = ((head.0 + 1) % numRows, head.1)
        case .left:
            newHead = (head.0, (head.1 - 1 + numCols) % numCols)
        case .right:
            newHead = (head.0, (head.1 + 1) % numCols)
        }

        if snake.contains(where: { $0 == newHead }) || poisonBlocks.contains(where: { $0 == newHead }) {
            gameOver = true
            return
        }

        snake.insert(newHead, at: 0)

        if newHead == food {
            score += 1
            spawnFood()
            spawnPoison()
        } else {
            snake.removeLast()
        }
    }


    func colorForCell(at pos: (Int, Int)) -> Color {
        if let head = snake.first, head == pos {
            return .green
        } else if snake.contains(where: { $0 == pos }) {
            return .green.opacity(0.7)
        } else if pos == food {
            return .red
        } else if poisonBlocks.contains(where: { $0 == pos }) {
            return .blue
        } else {
            return .black
        }
    }
}


#Preview {
    ContentView()
}
