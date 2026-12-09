// SPDX-License-Identifier: MPL-2.0
// This Source Code Form is subject to the terms of the Mozilla Public License, v. 2.0. If a copy of the MPL was not
// distributed with this file, You can obtain one at https://mozilla.org/MPL/2.0/.
import SwiftUI

/// The app that the UI test runner needs as its target. The test itself drives Settings.
@main
struct HostApp: App {
    var body: some Scene { WindowGroup { Text("Auto-Lock setup") } }
}
