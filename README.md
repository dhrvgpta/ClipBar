# ClipBar

A small clipboard history for the Mac menu bar, written in Swift and SwiftUI.

Copy something, then click the paperclip in the menu bar to see what you copied before. Click any item to put it back on the clipboard.

## What it does

- Keeps your last 50 copied items, newest first.
- Handles text and files. If you copy several files at once, it keeps the first one.
- Moves an item back to the top when you copy it again, so there are no duplicates.
- Lets you delete one item or clear everything.
- Keeps history in memory only. Nothing is saved to disk, and it's gone when you quit.

## How it works

macOS doesn't notify apps when the clipboard changes, so ClipBar checks the clipboard's change counter twice a second and reads the contents only when that number moves.

- [`ClipBoardManager.swift`](ClipBar/ClipBoardManager.swift): watches the clipboard and stores the history
- [`ClipBarApp.swift`](ClipBar/ClipBarApp.swift): the menu bar interface

## Build it

Requires macOS 26.5 or later and Xcode. Open `ClipBar.xcodeproj`, choose your own team under **Signing & Capabilities**, and run.
