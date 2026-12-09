//
//  Coordinator.swift
//  StackExchangeDemo
//
//  Created by Darktt on 2024/7/1.
//

import UIKit

public
class Coordinator
{
    // MARK: - Properties -
    
    public static
    let shared: Coordinator = Coordinator()
    
    fileprivate
    var currentViewController: UIViewController?
    
    // MARK: - Methods -
    // MARK: Initial Method
    
    private
    init()
    {
        
    }
    
    public
    func nextPage(_ page: Page)
    {
        switch page
        {
            case .detailImage(let logoInfo, let store):
                self.showDetailImage(with: logoInfo, store: store)
            
            case .activity(let image, let view):
                self.showActivity(with: image, sourceView: view)
        }
    }
    
    deinit
    {
        
    }
}

// MARK: - Private Methods -

private
extension Coordinator
{
    func showDetailImage(with logoInfo: LogoInfo, store: LogoSearchStore)
    {
        guard let viewController = self.currentViewController else {
            
            return
        }
        
        let detailViewController = LogoDetailViewController(with: logoInfo, store: store)
        
        if let splitViewController = viewController.splitViewController {
            
            let navigationController = UINavigationController(rootViewController: detailViewController)
            
            splitViewController.showDetailViewController(navigationController, sender: nil)
            return
        }
    }
    
    func showActivity(with image: UIImage, sourceView: UIView?)
    {
        guard let viewController = self.currentViewController else {
            
            return
        }
        
        let activityViewController = UIActivityViewController(activityItems: [image], applicationActivities: nil)
        activityViewController.popoverPresentationController.unwrapped {
            
            $0.sourceView = sourceView
        }
        
        viewController.present(activityViewController, animated: true, completion: nil)
    }
}

// MARK: - Coordinator.NavigationDelegate -

private
extension Coordinator
{
    class NavigationDelegate: NSObject
    {
        fileprivate
        unowned var parent: Coordinator!
        
        fileprivate
        init(parent: Coordinator) {
            
            self.parent = parent
        }
    }
}

extension Coordinator.NavigationDelegate: UINavigationControllerDelegate
{
    public
    func navigationController(_ navigationController: UINavigationController, didShow viewController: UIViewController, animated: Bool)
    {
        self.parent.currentViewController = viewController
    }
}

// MARK: - Coordinator.TabBarDelegate -

private
extension Coordinator
{
    class TabBarDelegate: NSObject
    {
        fileprivate
        unowned var parent: Coordinator!
        
        fileprivate
        init(parent: Coordinator) {
            
            self.parent = parent
        }
    }
}

extension Coordinator.TabBarDelegate: UITabBarControllerDelegate
{
    public
    func tabBarController(_ tabBarController: UITabBarController, didSelect viewController: UIViewController)
    {
        self.parent.currentViewController = viewController
    }
}

// MARK: - Coordinator.SplitViewControllerDelegate -

private
extension Coordinator
{
    class SplitViewControllerDelegate: NSObject
    {
        fileprivate
        unowned var parent: Coordinator!
        
        fileprivate
        init(parent: Coordinator) {
            
            self.parent = parent
        }
    }
}

extension Coordinator.SplitViewControllerDelegate: UISplitViewControllerDelegate
{
    func splitViewController(_ splitViewController: UISplitViewController, collapseSecondary secondaryViewController: UIViewController, onto primaryViewController: UIViewController) -> Bool
    {
        if let navigationController = secondaryViewController as? UINavigationController {
            
            let isMargePrimary = navigationController.topViewController is LogoDetailViewController
            
            return !isMargePrimary
        }
        
        return true
    }
    
    func splitViewController(_ svc: UISplitViewController, topColumnForCollapsingToProposedTopColumn proposedTopColumn: UISplitViewController.Column) -> UISplitViewController.Column
    {
        if let navigationController = svc.viewController(for: .secondary) as? UINavigationController {
            
            let isMargePrimary = navigationController.topViewController is LogoDetailViewController
            
            return isMargePrimary ? .secondary : .primary
        }
        
        return .primary
    }
}

// MARK: - Coordinator.Page -

public
extension Coordinator
{
    enum Page
    {
        case detailImage(LogoInfo, LogoSearchStore)
        
        case activity(UIImage, UIView?)
    }
}

// MARK: - Coordinator.NavigationController -

public
typealias NavigationController = Coordinator.NavigationController

public
extension Coordinator
{
    class NavigationController: UINavigationController
    {
        public override
        init(rootViewController: UIViewController)
        {
            super.init(rootViewController: rootViewController)
            
            let coordinator = Coordinator.shared
            coordinator.currentViewController = rootViewController
            
            let delegate = NavigationDelegate(parent: coordinator)
            
            self.delegate = delegate
        }
        
        required init?(coder aDecoder: NSCoder)
        {
            super.init(coder: aDecoder)
        }
    }
}

// MARK: - UITabbarController -

public
typealias TabBarController = Coordinator.TabBarController

public
extension Coordinator
{
    class TabBarController: UITabBarController
    {
        open override
        func viewDidLoad()
        {
            super.viewDidLoad()
            
            let viewController: UIViewController? = {
                
                guard let viewController = self.selectedViewController as? UINavigationController else {
                    
                    return self.selectedViewController
                }
                
                return viewController.topViewController
            }()
            
            let coordinator = Coordinator.shared
            coordinator.currentViewController = viewController
            
            let delegate = TabBarDelegate(parent: coordinator)
            
            self.delegate = delegate
        }
    }
}

// MARK: UISplitViewController

public
typealias SplitViewController = Coordinator.SplitViewController

public
extension Coordinator
{
    class SplitViewController: UISplitViewController
    {
        open override
        func viewDidLoad()
        {
            super.viewDidLoad()
            
            let coordinator = Coordinator.shared
            let delegate = SplitViewControllerDelegate(parent: coordinator)
            
            self.delegate = delegate
        }
    }
}
