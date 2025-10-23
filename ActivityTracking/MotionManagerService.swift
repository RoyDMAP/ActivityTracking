import Foundation
import Combine
import CoreMotion

class MotionManagerService: ObservableObject {
    private let motionManager = CMMotionManager()
    private let pedometer = CMPedometer()
    private let queue = OperationQueue()
    
    // Device Motion
    @Published var attitude: CMAttitude?
    @Published var gravity = CMAcceleration(x: 0, y: 0, z: 0)
    @Published var userAcceleration = CMAcceleration(x: 0, y: 0, z: 0)
    @Published var rotationRate = CMRotationRate(x: 0, y: 0, z: 0)
    
    // Activity Tracking
    @Published var stepCount: Int = 0
    @Published var distance: Double = 0.0
    @Published var acceleration: Double = 0.0
    @Published var rotation: Double = 0.0
    @Published var isTracking: Bool = false
    @Published var motivationalMessage: String = ""
    
    private var lastStepMilestone: Int = 0
    private var lastActivityTime: Date = Date()
    private var inactivityTimer: Timer?
    private let stepMilestone = 500
    private let inactivityThreshold: TimeInterval = 1800
    private let averageStepLength: Double = 0.762
    
    init() {
        setupInactivityTimer()
    }
    
    func requestPermissions() {
        if CMPedometer.isStepCountingAvailable() {
            print("Step counting is available")
        }
    }
    
    func startTracking() {
        isTracking = true
        startDeviceMotion()
        startPedometerUpdates()
        lastActivityTime = Date()
    }
    
    func stopTracking() {
        isTracking = false
        motionManager.stopDeviceMotionUpdates()
        pedometer.stopUpdates()
    }
    
    private func startDeviceMotion() {
        guard !motionManager.isDeviceMotionActive else { return }
        motionManager.deviceMotionUpdateInterval = 1.0 / 60.0
        
        motionManager.startDeviceMotionUpdates(using: .xArbitraryCorrectedZVertical, to: queue) { [weak self] motionData, error in
            guard let self = self, let data = motionData, error == nil else { return }
            
            DispatchQueue.main.async {
                self.attitude = data.attitude
                self.gravity = data.gravity
                self.userAcceleration = data.userAcceleration
                self.rotationRate = data.rotationRate
                
                // Calculate acceleration magnitude
                let x = data.userAcceleration.x
                let y = data.userAcceleration.y
                let z = data.userAcceleration.z
                self.acceleration = sqrt(x * x + y * y + z * z) * 9.81
                
                // Calculate rotation magnitude
                let rx = data.rotationRate.x
                let ry = data.rotationRate.y
                let rz = data.rotationRate.z
                self.rotation = sqrt(rx * rx + ry * ry + rz * rz) * (180.0 / .pi)
            }
        }
    }
    
    private func startPedometerUpdates() {
        guard CMPedometer.isStepCountingAvailable() else {
            print("Step counting not available")
            return
        }
        
        let calendar = Calendar.current
        let startDate = Date()
        _ = calendar.startOfDay(for: startDate)
        
        pedometer.startUpdates(from: startDate) { [weak self] data, error in
            guard let self = self, let pedometerData = data else {
                if let error = error {
                    print("Pedometer error: \(error.localizedDescription)")
                }
                return
            }
            
            DispatchQueue.main.async {
                self.stepCount = pedometerData.numberOfSteps.intValue
                
                if let distance = pedometerData.distance?.doubleValue {
                    self.distance = distance
                } else {
                    self.distance = Double(self.stepCount) * self.averageStepLength
                }
                
                self.checkMilestone()
                self.lastActivityTime = Date()
            }
        }
    }
    
    private func checkMilestone() {
        let currentMilestone = (stepCount / stepMilestone) * stepMilestone
        
        if currentMilestone > lastStepMilestone && currentMilestone > 0 {
            lastStepMilestone = currentMilestone
            showMotivationalMessage()
        }
    }
    
    private func showMotivationalMessage() {
        let messages = [
            "Keep going! 🎉",
            "Great job! 💪",
            "You're doing amazing! ⭐",
            "Fantastic progress! 🚀",
            "Keep up the good work! 👏"
        ]
        
        motivationalMessage = messages.randomElement() ?? "Keep moving!"
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
            self?.motivationalMessage = ""
        }
    }
    
    private func setupInactivityTimer() {
        inactivityTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            self?.checkInactivity()
        }
    }
    
    private func checkInactivity() {
        guard isTracking else { return }
        
        let inactiveTime = Date().timeIntervalSince(lastActivityTime)
        
        if inactiveTime >= inactivityThreshold && motivationalMessage.isEmpty {
            motivationalMessage = "Time to move! You've been inactive for a while. 🏃"
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 10) { [weak self] in
                self?.motivationalMessage = ""
            }
        }
    }
    
    deinit {
        inactivityTimer?.invalidate()
        stopTracking()
    }
}
