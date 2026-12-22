#!/bin/bash
# Ban gate for the library (Sources/ZTronTabView only; Demo and Tests may use anything).
# usage: Scripts/check-bans.sh      exit 0 = clean, exit 1 = any violation (every hit is printed as file:line: code).
#  Banned in library code: UIKit (import, `UIKit.` and every `UI*` type name, since SwiftUI re-exports UIKit),
#  ObservableObject / StateObject / ObservedObject / EnvironmentObject, Combine, AnyObject and class declarations,
#  AnyView / AnyShape / AnyTransition / AnyHashable / AnyPublisher, protocol existentials (`any P`), reflection and
#  private API (Mirror, NSClassFromString, value(forKey:), perform), @objc / NSObject, unsafeFlags.
#  Every file that imports SwiftUI must start with `#if os(iOS)` so `swift build` / `swift test` work on macOS.
#  Comments (// … and /* … */) and string literals are ignored. Fixtures check the patterns before the scan.
cd "$(dirname "$0")/.." || exit 1
python3 -I - <<'PY'
import os, re, sys

ROOT = "Sources/ZTronTabView"
GUARD = "#if os(iOS)"
BANNED = [
    ("uikit", re.compile(r"\bimport\s+UIKit\b|\bUIKit\.|\bUI[A-Z]\w*")),
    ("observable-object", re.compile(r"\bObservableObject\b|\b(?:@)?(?:StateObject|ObservedObject|EnvironmentObject)\b")),
    ("combine", re.compile(r"\bimport\s+Combine\b|\bCombine\.|\b(?:AnyCancellable|PassthroughSubject|CurrentValueSubject|AnyPublisher|Publishers)\b")),
    ("any-object-or-class", re.compile(r"\bAnyObject\b|\b(?:final\s+)?class\s+[A-Z]\w*|\bNSObject\b|@objc\b")),
    ("type-erasure", re.compile(r"\bAny(?:View|Shape|Transition|Hashable|Gesture|Layout)\b")),
    ("existential", re.compile(r"\bany\s+[A-Z]\w*")),
    ("reflection-or-private-api", re.compile(r"\bMirror\(|\bNSClassFromString\b|\bvalue\(forKey|\bperform\(|\bunsafeBitCast\b|\bunsafeFlags\b")),
]

# The gate's own check: (code line, expected ban key or "none").
FIXTURES = [
    ("import UIKit", "uikit"),
    ("let v = UIKit.UIView()", "uikit"),
    ("let c: UIColor = .red", "uikit"),
    ("struct R: UIViewRepresentable {}", "uikit"),
    ("final class Model: ObservableObject {}", "observable-object"),
    ("@StateObject private var m = Model()", "observable-object"),
    ("@ObservedObject var m: Model", "observable-object"),
    ("@EnvironmentObject var m: Model", "observable-object"),
    ("import Combine", "combine"),
    ("var bag = Set<AnyCancellable>()", "combine"),
    ("let s = PassthroughSubject<Int, Never>()", "combine"),
    ("protocol P: AnyObject {}", "any-object-or-class"),
    ("final class Box {}", "any-object-or-class"),
    ("class Coordinator: NSObject {}", "any-object-or-class"),
    ("@objc func f() {}", "any-object-or-class"),
    ("let v = AnyView(EmptyView())", "type-erasure"),
    ("let s = AnyShape(Circle())", "type-erasure"),
    ("let t = AnyTransition.opacity", "type-erasure"),
    ("var d: [AnyHashable: Int] = [:]", "type-erasure"),
    ("var items: [any ZTronTabContent] = []", "existential"),
    ("let m = Mirror(reflecting: v)", "reflection-or-private-api"),
    ("let c = NSClassFromString(name)", "reflection-or-private-api"),
    ("let x = o.value(forKey: k)", "reflection-or-private-api"),
    (".unsafeFlags([\"-Ounchecked\"])", "reflection-or-private-api"),
    ("struct ZTronTabView<Selection: Hashable, Content: ZTronTabContent>: View {}", "none"),
    ("let anyway = 1", "none"),
    ("@Environment(\\.horizontalSizeClass) private var h: UserInterfaceSizeClass?", "none"),
    ("public var ztronTabBarVisibility: Visibility", "none"),
    ("case classic", "none"),
    ("func classify() {}", "none"),
    ("let companyUI = 3", "none"),
]

def classify(code):
    for key, pattern in BANNED:
        if pattern.search(code): return key
    return "none"

fixture_bad = [f"fixture `{code}`: {classify(code)}, expected {want}" for code, want in FIXTURES if classify(code) != want]

def code_lines(path):
    """(line number, code with comments and string literals removed) for every line of the file."""
    in_block = False
    for n, raw in enumerate(open(path, encoding="utf-8"), 1):
        line, out, i = raw.rstrip("\n"), "", 0
        while i < len(line):
            if in_block:
                j = line.find("*/", i)
                if j < 0: i = len(line)
                else: in_block, i = False, j + 2
            elif line.startswith("/*", i): in_block, i = True, i + 2
            elif line.startswith("//", i): i = len(line)
            elif line[i] == '"':
                j = i + 1
                while j < len(line) and line[j] != '"':
                    j += 2 if line[j] == "\\" else 1
                out, i = out + '""', j + 1
            else: out, i = out + line[i], i + 1
        yield n, out

files = sorted(os.path.join(d, n) for d, _, names in os.walk(ROOT) for n in names if n.endswith(".swift"))
bad = []
for path in files:
    lines = list(code_lines(path))
    for n, code in lines:
        key = classify(code)
        if key != "none": bad.append(f"{path}:{n}: banned ({key}): {code.strip()}")
    if any(re.search(r"\bimport\s+SwiftUI\b", c) for _, c in lines):
        first = next((c.strip() for _, c in lines if c.strip()), "")
        if first != GUARD:
            bad.append(f"{path}:1: imports SwiftUI but its first code line is `{first}`, expected `{GUARD}`")

bad = fixture_bad + bad
for b in bad: print(b)
print(f"check-bans: {len(FIXTURES)} fixtures, {len(files)} files scanned, {len(bad)} violation(s)")
sys.exit(1 if bad else 0)
PY
