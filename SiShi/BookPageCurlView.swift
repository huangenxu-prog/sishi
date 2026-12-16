import SwiftUI
import UIKit

/// Native iOS physical book-page-curl container wrapping UIPageViewController(.pageCurl).
struct BookPageCurlView: UIViewControllerRepresentable {
    @Binding var currentDate: Date
    @Binding var navigationTrigger: UUID
    let onSelectDateTap: () -> Void
    let onReturnTodayTap: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIViewController(context: Context) -> UIPageViewController {
        let controller = UIPageViewController(
            transitionStyle: .pageCurl,
            navigationOrientation: .horizontal,
            options: [.spineLocation: NSNumber(value: UIPageViewController.SpineLocation.min.rawValue)]
        )
        controller.dataSource = context.coordinator
        controller.delegate = context.coordinator
        controller.view.backgroundColor = UIColor(red: 0.929, green: 0.941, blue: 0.937, alpha: 1.0)

        let initialVC = context.coordinator.hostingController(for: currentDate)
        controller.setViewControllers([initialVC], direction: .forward, animated: false)
        context.coordinator.lastTrigger = navigationTrigger
        return controller
    }

    func updateUIViewController(_ uiViewController: UIPageViewController, context: Context) {
        context.coordinator.parent = self
        if context.coordinator.lastTrigger != navigationTrigger {
            context.coordinator.lastTrigger = navigationTrigger
            let currentDisplayed = (uiViewController.viewControllers?.first as? DateHostingController)?.pageDate
            let direction: UIPageViewController.NavigationDirection
            if let displayed = currentDisplayed, currentDate < displayed {
                direction = .reverse
            } else {
                direction = .forward
            }
            let targetVC = context.coordinator.hostingController(for: currentDate)
            uiViewController.setViewControllers([targetVC], direction: direction, animated: true)
        }
    }

    final class DateHostingController: UIHostingController<CalendarPageView> {
        let pageDate: Date

        init(date: Date, rootView: CalendarPageView) {
            self.pageDate = date
            super.init(rootView: rootView)
            self.view.backgroundColor = UIColor(red: 0.929, green: 0.941, blue: 0.937, alpha: 1.0)
        }

        @MainActor required dynamic init?(coder aDecoder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }
    }

    final class Coordinator: NSObject, UIPageViewControllerDataSource, UIPageViewControllerDelegate {
        var parent: BookPageCurlView
        var lastTrigger: UUID = UUID()
        private let calendar = Calendar(identifier: .gregorian)

        init(_ parent: BookPageCurlView) {
            self.parent = parent
        }

        func hostingController(for date: Date) -> DateHostingController {
            let normalized = calendar.startOfDay(for: date)
            let pageView = CalendarPageView(
                date: normalized,
                onSelectDateTap: parent.onSelectDateTap,
                onReturnTodayTap: parent.onReturnTodayTap
            )
            return DateHostingController(date: normalized, rootView: pageView)
        }

        func pageViewController(
            _ pageViewController: UIPageViewController,
            viewControllerBefore viewController: UIViewController
        ) -> UIViewController? {
            guard let vc = viewController as? DateHostingController,
                  let prevDate = calendar.date(byAdding: .day, value: -1, to: vc.pageDate) else {
                return nil
            }
            return hostingController(for: prevDate)
        }

        func pageViewController(
            _ pageViewController: UIPageViewController,
            viewControllerAfter viewController: UIViewController
        ) -> UIViewController? {
            guard let vc = viewController as? DateHostingController,
                  let nextDate = calendar.date(byAdding: .day, value: 1, to: vc.pageDate) else {
                return nil
            }
            return hostingController(for: nextDate)
        }

        func pageViewController(
            _ pageViewController: UIPageViewController,
            didFinishAnimating finished: Bool,
            previousViewControllers: [UIViewController],
            transitionCompleted completed: Bool
        ) {
            guard completed,
                  let currentVC = pageViewController.viewControllers?.first as? DateHostingController else {
                return
            }
            parent.currentDate = currentVC.pageDate
        }
    }
}
