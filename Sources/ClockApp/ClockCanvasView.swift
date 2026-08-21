import SwiftUI

public struct ClockCanvasView: View {
    @ObservedObject public var model: ClockDataModel
    
    public init(model: ClockDataModel) {
        self.model = model
    }
    
    public var body: some View {
        GeometryReader { geometry in
            let totalWidth = geometry.size.width
            let totalHeight = geometry.size.height
            
            // Grid definition: 26 columns (0..25) and 6 rows (0..5)
            // Each grid cell is 2 units wide by 2 units high
            let gridUnitsX: CGFloat = 25.0 * 2.0 + 2.0 // 52 units
            let gridUnitsY: CGFloat = 5.0 * 2.0 + 2.0  // 12 units
            
            let paddingX: CGFloat = 24.0
            let paddingY: CGFloat = 20.0
            
            let availableWidth = max(10, totalWidth - paddingX * 2)
            let availableHeight = max(10, totalHeight - paddingY * 2)
            
            let unitScale = min(availableWidth / gridUnitsX, availableHeight / gridUnitsY)
            let step = unitScale * 2.0
            let clockRadius = unitScale * 0.98
            
            let gridWidth = CGFloat(ClockDataModel.totalCols - 1) * step
            let gridHeight = CGFloat(ClockDataModel.totalRows - 1) * step
            
            let startX = (totalWidth - gridWidth) / 2.0
            let startY = (totalHeight - gridHeight) / 2.0
            
            let theme = model.currentTheme
            
            ZStack {
                // Window Background
                theme.backgroundColor
                    .cornerRadius(18)
                
                // Clock Lines Canvas
                Canvas { context, size in
                    let strokeWidth = max(2.5, unitScale * 0.32)
                    let strokeStyle = StrokeStyle(lineWidth: strokeWidth, lineCap: .round, lineJoin: .round)
                    
                    for digitIndex in 0..<6 {
                        let colBase = ClockDataModel.colStarts[digitIndex]
                        
                        for idx in 0..<24 {
                            let globalIdx = digitIndex * 24 + idx
                            let val = model.clockStates[globalIdx].currentVal
                            
                            let cRel = idx / 6
                            let r = 5 - (idx % 6)
                            
                            let gx = colBase + cRel
                            let gy = r
                            
                            let cx = startX + CGFloat(gx) * step
                            let cy = startY + CGFloat(gy) * step
                            let center = CGPoint(x: cx, y: cy)
                            
                            // Minute hand: angle = val * 2pi / 60, length = 1.0 * clockRadius
                            let aMin = val * 2.0 * Double.pi / 60.0
                            let mTip = CGPoint(
                                x: cx + clockRadius * 1.0 * sin(aMin),
                                y: cy - clockRadius * 1.0 * cos(aMin)
                            )
                            
                            // Hour hand: angle = val * 2pi / 720, length = 0.8 * clockRadius
                            let aHr = val * 2.0 * Double.pi / 720.0
                            let hTip = CGPoint(
                                x: cx + clockRadius * 0.8 * sin(aHr),
                                y: cy - clockRadius * 0.8 * cos(aHr)
                            )
                            
                            // Draw glow if theme supports it
                            if let glow = theme.glowColor {
                                var glowPath = Path()
                                glowPath.move(to: mTip)
                                glowPath.addLine(to: center)
                                glowPath.addLine(to: hTip)
                                context.stroke(
                                    glowPath,
                                    with: .color(glow),
                                    style: StrokeStyle(lineWidth: strokeWidth * 1.6, lineCap: .round, lineJoin: .round)
                                )
                            }
                            
                            // Draw minute hand line
                            var mPath = Path()
                            mPath.move(to: center)
                            mPath.addLine(to: mTip)
                            context.stroke(mPath, with: .color(theme.handColor), style: strokeStyle)
                            
                            // Draw hour hand line
                            var hPath = Path()
                            hPath.move(to: center)
                            hPath.addLine(to: hTip)
                            context.stroke(hPath, with: .color(theme.hourHandColor), style: strokeStyle)
                        }
                    }
                }
            }
        }
    }
}
