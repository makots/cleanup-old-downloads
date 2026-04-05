import Foundation
import os

let logger = Logger(subsystem: "com.makots.cleanup-downloads", category: "cleanup")

let fileManager = FileManager.default
let downloadsURL = fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Downloads")
let daysThreshold = 60
let calendar = Calendar.current

guard let thresholdDate = calendar.date(byAdding: .day, value: -daysThreshold, to: Date()) else {
    logger.error("Could not calculate threshold date")
    exit(1)
}

let dateFormatter = DateFormatter()
dateFormatter.dateFormat = "yyyy-MM-dd"

logger.notice("Starting cleanup: moving files older than \(daysThreshold) days from Downloads to Trash")

do {
    let contents = try fileManager.contentsOfDirectory(
        at: downloadsURL,
        includingPropertiesForKeys: [.contentModificationDateKey, .isRegularFileKey, .isDirectoryKey, .isSymbolicLinkKey],
        options: [.skipsHiddenFiles]
    )

    var trashedCount = 0
    var errorCount = 0

    for itemURL in contents {
        let resourceValues = try itemURL.resourceValues(forKeys: [.contentModificationDateKey, .isSymbolicLinkKey])

        if resourceValues.isSymbolicLink == true {
            continue
        }

        guard let modificationDate = resourceValues.contentModificationDate else {
            logger.warning("Could not get modification date for \(itemURL.lastPathComponent, privacy: .public), skipping")
            continue
        }

        if modificationDate < thresholdDate {
            do {
                var resultingURL: NSURL?
                try fileManager.trashItem(at: itemURL, resultingItemURL: &resultingURL)
                let dateStr = dateFormatter.string(from: modificationDate)
                logger.notice("Trashed: \(itemURL.lastPathComponent, privacy: .public) (modified: \(dateStr, privacy: .public))")
                trashedCount += 1
            } catch {
                logger.error("Error trashing \(itemURL.lastPathComponent, privacy: .public): \(error.localizedDescription, privacy: .public)")
                errorCount += 1
            }
        }
    }

    logger.notice("Cleanup complete: \(trashedCount) items moved to Trash, \(errorCount) errors")
} catch {
    logger.error("Error reading Downloads directory: \(error.localizedDescription)")
    exit(1)
}
