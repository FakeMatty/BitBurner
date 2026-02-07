import SpriteKit

class VirtualJoystick: SKNode {
    let baseNode: SKShapeNode
    let thumbNode: SKShapeNode
    let baseRadius: CGFloat
    let thumbRadius: CGFloat
    var isActive: Bool = false
    var trackedTouch: UITouch?

    var direction: CGPoint = .zero
    var magnitude: CGFloat = 0

    init(baseRadius: CGFloat = 50, thumbRadius: CGFloat = 22) {
        self.baseRadius = baseRadius
        self.thumbRadius = thumbRadius

        baseNode = SKShapeNode(circleOfRadius: baseRadius)
        baseNode.fillColor = SKColor(white: 0.2, alpha: 0.5)
        baseNode.strokeColor = SKColor(white: 0.5, alpha: 0.6)
        baseNode.lineWidth = 2

        thumbNode = SKShapeNode(circleOfRadius: thumbRadius)
        thumbNode.fillColor = SKColor(white: 0.6, alpha: 0.7)
        thumbNode.strokeColor = SKColor(white: 0.8, alpha: 0.8)
        thumbNode.lineWidth = 1.5

        super.init()

        addChild(baseNode)
        addChild(thumbNode)
        self.alpha = 0.6
        self.zPosition = 1000
        self.isUserInteractionEnabled = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func beginTracking(touch: UITouch, in node: SKNode) {
        let loc = touch.location(in: self)
        let dist = hypot(loc.x, loc.y)
        if dist <= baseRadius * 1.5 {
            isActive = true
            trackedTouch = touch
            updateThumb(location: loc)
            self.alpha = 0.9
        }
    }

    func continueTracking(touch: UITouch, in node: SKNode) {
        guard isActive, touch === trackedTouch else { return }
        let loc = touch.location(in: self)
        updateThumb(location: loc)
    }

    func endTracking(touch: UITouch) {
        guard touch === trackedTouch else { return }
        isActive = false
        trackedTouch = nil
        direction = .zero
        magnitude = 0
        thumbNode.position = .zero
        self.alpha = 0.6
    }

    private func updateThumb(location: CGPoint) {
        let dist = hypot(location.x, location.y)
        let maxDist = baseRadius

        if dist > 0 {
            direction = CGPoint(x: location.x / dist, y: location.y / dist)
            magnitude = min(dist / maxDist, 1.0)
        } else {
            direction = .zero
            magnitude = 0
        }

        let clampedDist = min(dist, maxDist)
        if dist > 0 {
            thumbNode.position = CGPoint(
                x: (location.x / dist) * clampedDist,
                y: (location.y / dist) * clampedDist
            )
        }
    }
}

// MARK: - Action Button

class ActionButton: SKNode {
    let background: SKShapeNode
    let label: SKLabelNode
    let radius: CGFloat
    var isPressed: Bool = false
    var trackedTouch: UITouch?
    var onPress: (() -> Void)?
    var onRelease: (() -> Void)?

    init(radius: CGFloat = 30, text: String, color: SKColor) {
        self.radius = radius

        background = SKShapeNode(circleOfRadius: radius)
        background.fillColor = color.withAlphaComponent(0.5)
        background.strokeColor = color.withAlphaComponent(0.8)
        background.lineWidth = 2

        label = SKLabelNode(fontNamed: "Helvetica-Bold")
        label.text = text
        label.fontSize = 14
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center

        super.init()

        addChild(background)
        addChild(label)
        self.zPosition = 1000
        self.isUserInteractionEnabled = false
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) not implemented")
    }

    func checkPress(touch: UITouch, in node: SKNode) -> Bool {
        let loc = touch.location(in: self)
        let dist = hypot(loc.x, loc.y)
        if dist <= radius * 1.3 {
            isPressed = true
            trackedTouch = touch
            background.alpha = 1.0
            onPress?()
            return true
        }
        return false
    }

    func checkRelease(touch: UITouch) {
        guard touch === trackedTouch else { return }
        isPressed = false
        trackedTouch = nil
        background.alpha = 0.5
        onRelease?()
    }
}
