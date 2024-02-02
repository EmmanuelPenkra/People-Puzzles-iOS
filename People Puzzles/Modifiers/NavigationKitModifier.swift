//
//  NavigationKitModifier.swift
//  People Puzzles
//
//  Created by Emmanuel Gyekye Atta-Penkra on 2/1/24.
//

import SwiftUI

struct NavigationKitModifier<V>: ViewModifier where V: View {
    
    @Binding var isPresented: Bool
    @State var isPresentedInternal: Bool = false
//    let edge: Edge
//    let speed: Double
    
    @StateObject var navigationKitVM: NavigationKitViewModel
//    @State var showView: Bool
    let view: () -> V
    
    @State var offsetY: CGFloat = 0
    @State var offsetX: CGFloat = 0
    
    init(isPresented: Binding<Bool>, edge: Edge, shouldAnimate: Bool, view: @escaping () -> V){
        self._isPresented = isPresented
//        self.edge = edge
//        self.speed = speed
        self._navigationKitVM = StateObject(wrappedValue: NavigationKitViewModel(edge: edge, shouldAnimate: shouldAnimate))
        self.view = view
//        self.showView = isPresented.wrappedValue
    }
    
    func body(content: Content) -> some View {
        ZStack {
            content
            
//            GeometryReader { proxy in
                NavigationUIKit(launch: $isPresentedInternal, content: view)
                    .environmentObject(navigationKitVM)
                    .allowsHitTesting(isPresented)
//            }
//            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .onChange(of: isPresented) { newValue in
            if newValue {
                isPresentedInternal = true
            } else if isPresentedInternal {
                navigationKitVM.dismissView()
            }
        }
        .onChange(of: isPresentedInternal){ newValue in
            isPresented = newValue
        }
    }
}

struct NavigationUIKit<Content: View>: UIViewRepresentable {
    
    @EnvironmentObject var navigationKitVM: NavigationKitViewModel
    @Binding var launch: Bool
    @ViewBuilder let content: () -> Content
//    @StateObject var navigationKitVM = NavigationKitViewModel(edge: <#Edge#>)
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
//        view.translatesAutoresizingMaskIntoConstraints = false
//        view.backgroundColor = .red
        
        let contentx = UIView()
//        let contentx = UIHostingController(rootView: content(), ignoreSafeArea: true).view!
        contentx.translatesAutoresizingMaskIntoConstraints = false
        contentx.backgroundColor = .clear
////        contentx.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
//        contentx.backgroundColor = .blue
//
        view.addSubview(contentx)
//        view.backgroundColor = .green
        
        let animateToTop = navigationKitVM.edge == .top || navigationKitVM.edge == .bottom
        context.coordinator.topConstraint = contentx.topAnchor.constraint(equalTo: view.topAnchor, constant:  animateToTop ? UIScreen.main.bounds.height : 0)
        context.coordinator.topConstraint?.isActive = true
        
        context.coordinator.leadingConstraint = contentx.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: animateToTop ? 0 : UIScreen.main.bounds.width)
        context.coordinator.leadingConstraint?.isActive = true

        NSLayoutConstraint.activate([
//            contentx.topAnchor.constraint(equalTo: view.topAnchor),
//            contentx.bottomAnchor.constraint(equalTo: view.bottomAnchor),
//            contentx.leadingAnchor.constraint(equalTo: view.leadingAnchor),
//            contentx.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentx.heightAnchor.constraint(equalTo: view.heightAnchor),
            contentx.widthAnchor.constraint(equalTo: view.widthAnchor),
//            contentx.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            contentx.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        
        let gesture = UIPanGestureRecognizer(target: context.coordinator, action: #selector(context.coordinator.dragAway(gesture:)))
        gesture.delegate = context.coordinator
        gesture.delaysTouchesBegan = false
        
        view.addGestureRecognizer(gesture)
        view.tag = 99999
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
//        print("Subviews", uiView.subviews.count)
        
//        print("Offset", navigationKitVM.offsetX, context.coordinator.leadingConstraint?.constant)
//        DispatchQueue.main.async { [self] in
        if let constraint = context.coordinator.leadingConstraint, let offset = navigationKitVM.offsetX, constraint.constant != offset {
            constraint.constant = max(0, offset)
            
            UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut, animations: {
                uiView.layoutIfNeeded()
            })
        }
        
        if let constraint = context.coordinator.topConstraint, let offset = navigationKitVM.offsetY, constraint.constant != offset {
            constraint.constant = max(0, offset)
            
            UIView.animate(withDuration: 0.2, delay: 0, options: .curveEaseOut, animations: {
                uiView.layoutIfNeeded()
            })
        }
        
        let animateToTop = navigationKitVM.edge == .top || navigationKitVM.edge == .bottom
        let view = uiView.subviews.first!
        
//        if (navigationKitVM.shouldDismissView && launch) || (!navigationKitVM.shouldDismissView && !launch) {
//        print("Navigation", navigationKitVM.shouldDismissView, launch, context.coordinator.launched)
        if navigationKitVM.shouldDismissView && launch {
            
            DispatchQueue.main.async {
                navigationKitVM.shouldDismissView = false
                navigationKitVM.offsetX = nil
                navigationKitVM.offsetY = nil
            }
            
            if animateToTop {
                context.coordinator.topConstraint?.constant = UIScreen.main.bounds.height
            } else {
                context.coordinator.leadingConstraint?.constant = UIScreen.main.bounds.width
            }
            
            if navigationKitVM.animateExit {
                UIView.animate(withDuration: navigationKitVM.dismissDuration, delay: 0, options: .curveEaseOut, animations: {
                    uiView.layoutIfNeeded()
                }) { bool in
                    if animateToTop {
                        context.coordinator.leadingConstraint?.constant = 0
                        context.coordinator.topConstraint?.constant = UIScreen.main.bounds.height
                    } else {
                        context.coordinator.leadingConstraint?.constant = UIScreen.main.bounds.width
                        context.coordinator.topConstraint?.constant = 0
                    }
                    view.subviews.first?.removeFromSuperview()
                    launch = false
                }
            } else {
                uiView.layoutIfNeeded()
                if animateToTop {
                    context.coordinator.leadingConstraint?.constant = 0
                    context.coordinator.topConstraint?.constant = UIScreen.main.bounds.height
                } else {
                    context.coordinator.leadingConstraint?.constant = UIScreen.main.bounds.width
                    context.coordinator.topConstraint?.constant = 0
                }
                view.subviews.first!.removeFromSuperview()
                launch = false
            }
            return
        }
        
        if launch == context.coordinator.launched { return }
        
        context.coordinator.launched = launch
        
        if !launch { return }
        
        let contentx = UIHostingController(rootView: content().environmentObject(navigationKitVM)).view!
        contentx.translatesAutoresizingMaskIntoConstraints = false
        contentx.backgroundColor = .clear
//        contentx.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
//        contentx.backgroundColor = .blue
        view.addSubview(contentx)
        
//        context.coordinator.topConstraint = contentx.topAnchor.constraint(equalTo: uiView.topAnchor, constant: UIScreen.main.bounds.height)
//        context.coordinator.topConstraint.isActive = true
        
        NSLayoutConstraint.activate([
            contentx.topAnchor.constraint(equalTo: view.topAnchor),
            contentx.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            contentx.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            contentx.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            contentx.heightAnchor.constraint(equalTo: view.heightAnchor),
            contentx.widthAnchor.constraint(equalTo: view.widthAnchor),
//            contentx.centerXAnchor.constraint(equalTo: view.centerXAnchor),
//            contentx.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
        
        switch navigationKitVM.edge {
        case .leading, .trailing:
            context.coordinator.leadingConstraint?.constant = 0
        case .top, .bottom:
            context.coordinator.topConstraint?.constant = 0
        }
        
        if navigationKitVM.animateEntry {
            UIView.animate(withDuration: 0.25, delay: 0, options: .curveEaseOut, animations: {
                uiView.layoutIfNeeded()
            })
        } else {
            uiView.layoutIfNeeded()
        }
//        }
    }
    
    func makeCoordinator() -> Coordinator { // make coordinator
        return Coordinator(parent: self)
    }
    
    class Coordinator: NSObject, UIGestureRecognizerDelegate {
        
        let parent: NavigationUIKit
        var launched: Bool = false
        
        var topConstraint: NSLayoutConstraint? = nil
        var leadingConstraint: NSLayoutConstraint? = nil
        
        init(parent: NavigationUIKit) {
            self.parent = parent
        }
        
        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            if gestureRecognizer.view?.tag == 99999 {
//                print("Swipe Away", parent.navigationKitVM.canSwipeAway)
                return parent.navigationKitVM.canSwipeAway
            }
            
            return true
        }
        
        @objc func dragAway(gesture: UIPanGestureRecognizer) {
            switch gesture.state {
            case .began, .changed:
                let translation = gesture.translation(in: gesture.view)
                switch parent.navigationKitVM.edge {
                case .top, .bottom:
                    parent.navigationKitVM.offsetY = max(0, translation.y)
                default:
                    parent.navigationKitVM.offsetX = max(0, translation.x)
                }
            case .ended:
                let swipeVelocityThreshold: CGFloat = 500
                let velocity = gesture.velocity(in: gesture.view)
                let shoulddismiss: Bool
                switch parent.navigationKitVM.edge {
                case .top, .bottom:
                    shoulddismiss = (velocity.y) > swipeVelocityThreshold
                default:
                    shoulddismiss = (velocity.x) > swipeVelocityThreshold
                }
                
                if shoulddismiss {
                    parent.navigationKitVM.dismissView()
                } else {
                    switch parent.navigationKitVM.edge {
                    case .top, .bottom:
                        parent.navigationKitVM.offsetY = 0
                    default:
                        parent.navigationKitVM.offsetX = 0
                    }
                }
            default:
                return
            }
        }
    }
}

class NavigationKitViewModel: ObservableObject {
    
    @Published var canSwipeAway = false
    @Published var shouldDismissView = false
    @Published var offsetX: CGFloat? = nil
    @Published var offsetY: CGFloat? = nil
    
    var dismissDuration: Double = 0.25
    var animateExit: Bool
    let animateEntry: Bool
    
    var edge: Edge
    
    init(edge: Edge, shouldAnimate: Bool){
        self.edge = edge
        self.animateEntry = shouldAnimate
        self.animateExit = shouldAnimate
    }
    
    func dismissView(edge: Edge? = nil, shouldAnimate: Bool? = nil){
        offsetX = offsetX == 0 ? nil : offsetX
        offsetY = offsetY == 0 ? nil : offsetY
        
        self.edge = edge ?? self.edge
        self.animateExit = shouldAnimate ?? animateEntry
        self.shouldDismissView = true
    }
    
    func updateYOffset(_ value: CGFloat?){
        if canSwipeAway { return }
        offsetY = value
    }
    
    func updateXOffset(_ value: CGFloat?){
        if canSwipeAway { return }
        offsetX = value
    }
}

extension View {
    func navigationKitModifier<V>(isPresented: Binding<Bool>, edge: Edge = .trailing, shouldAnimate: Bool = true, content: @escaping () -> V) -> some View where V: View {
        modifier(
            NavigationKitModifier(isPresented: isPresented, edge: edge, shouldAnimate: shouldAnimate, view: content)
        )
    }
}
