#!/usr/bin/env python3
"""Create a new iOS app repo from the bundled SwiftUI skeleton.

Copies assets/template, substitutes the project identifiers into file contents and file
names, and refuses to touch a non-empty destination. Only Python 3 stdlib is used so the
script runs on a clean macOS without extra setup.
"""

import argparse
import os
import re
import shutil
import sys

TOKENS = ("{{APP_NAME}}", "{{KIT_NAME}}", "{{BUNDLE_ID}}", "{{APP_GROUP}}", "{{IOS_TARGET}}", "{{IOS_MAJOR}}")

TEXT_SUFFIXES = {
    ".md",
    ".mdc",
    ".swift",
    ".json",
    ".yml",
    ".yaml",
    ".pbxproj",
    ".xcscheme",
    ".xcworkspacedata",
    ".plist",
    ".storyboard",
    ".xcstrings",
    ".xcprivacy",
}

# Dotfiles carry no suffix but are still plain text.
TEXT_NAMES = {".gitignore", ".swiftformat"}

SKIP_NAMES = {".DS_Store"}

MODULE_RE = re.compile(r"^[A-Z][A-Za-z0-9]{1,29}$")
BUNDLE_RE = re.compile(r"^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)+$")
ORG_RE = re.compile(r"^[A-Za-z][A-Za-z0-9-]*(\.[A-Za-z0-9-]+)*$")
APP_GROUP_RE = re.compile(r"^group\.[A-Za-z0-9.-]+$")


def fail(message):
    print(f"error: {message}", file=sys.stderr)
    sys.exit(2)


def is_text(name):
    return os.path.splitext(name)[1] in TEXT_SUFFIXES or name in TEXT_NAMES


def substitute(text, values):
    for token, value in values.items():
        text = text.replace(token, value)
    return text


def build_values(args):
    if not MODULE_RE.match(args.name):
        fail(
            f"product name {args.name!r} is not a Swift module name; "
            "use 2-30 letters/digits starting with an uppercase letter (e.g. Trailbook)"
        )
    if not MODULE_RE.match(args.kit):
        fail(f"package name {args.kit!r} is not a Swift module name (e.g. {args.name}Kit)")
    if not ORG_RE.match(args.org_prefix):
        fail(f"organization prefix {args.org_prefix!r} must look like com.acme")
    if not BUNDLE_RE.match(args.bundle_id):
        fail(f"bundle id {args.bundle_id!r} must be reverse-DNS, e.g. com.acme.trailbook")
    if not args.bundle_id.startswith(args.org_prefix + "."):
        fail(f"bundle id {args.bundle_id!r} must start with the organization prefix {args.org_prefix!r}")

    app_group = args.app_group or f"group.{args.bundle_id}"
    if not APP_GROUP_RE.match(app_group):
        fail(f"app group {app_group!r} must look like group.com.acme.trailbook")

    if not 17 <= args.ios <= 26:
        fail("minimum iOS must be 17 or newer: the skeleton uses @Observable and NavigationStack")

    return {
        "{{APP_NAME}}": args.name,
        "{{KIT_NAME}}": args.kit,
        "{{BUNDLE_ID}}": args.bundle_id,
        "{{APP_GROUP}}": app_group,
        "{{IOS_TARGET}}": f"{args.ios}.0",
        "{{IOS_MAJOR}}": str(args.ios),
    }


def copy_tree(source, destination, values):
    written = 0
    for dirpath, dirnames, filenames in os.walk(source):
        dirnames[:] = sorted(d for d in dirnames if d not in SKIP_NAMES)
        relative_dir = os.path.relpath(dirpath, source)
        target_dir = destination if relative_dir == "." else os.path.join(
            destination, substitute(relative_dir, values)
        )
        os.makedirs(target_dir, exist_ok=True)

        for filename in sorted(filenames):
            if filename in SKIP_NAMES:
                continue
            source_file = os.path.join(dirpath, filename)
            target_file = os.path.join(target_dir, substitute(filename, values))

            if is_text(filename):
                with open(source_file, encoding="utf-8", newline="") as handle:
                    content = substitute(handle.read(), values)
                with open(target_file, "w", encoding="utf-8", newline="") as handle:
                    handle.write(content)
                shutil.copymode(source_file, target_file)
            else:
                shutil.copy2(source_file, target_file)
            written += 1
    return written


def main():
    parser = argparse.ArgumentParser(description="Scaffold a new iOS app from the bundled SwiftUI skeleton.")
    parser.add_argument("--name", required=True, help="product/module name, PascalCase (e.g. Trailbook)")
    parser.add_argument("--bundle-id", required=True, help="reverse-DNS bundle id (e.g. com.acme.trailbook)")
    parser.add_argument("--org-prefix", required=True, help="organization prefix (e.g. com.acme)")
    parser.add_argument("--path", help="destination project root; defaults to ./<name>")
    parser.add_argument("--kit", help="local package name; defaults to <name>Kit")
    parser.add_argument("--ios", type=int, default=17, help="minimum iOS major version; defaults to 17")
    parser.add_argument("--app-group", help="app group id; defaults to group.<bundle-id>")
    args = parser.parse_args()

    if args.kit is None:
        args.kit = args.name + "Kit"
    if args.path is None:
        args.path = os.path.join(os.getcwd(), args.name)
    destination = os.path.abspath(os.path.expanduser(args.path))

    template = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "template")
    if not os.path.isdir(template):
        fail(f"template missing at {template}")

    values = build_values(args)

    if os.path.exists(destination):
        if not os.path.isdir(destination):
            fail(f"{destination} already exists and is not a directory")
        if os.listdir(destination):
            fail(f"{destination} is not empty; pick a new path instead of mixing skeletons")

    written = copy_tree(template, destination, values)

    leftovers = []
    for dirpath, _, filenames in os.walk(destination):
        for filename in filenames:
            if not is_text(filename):
                continue
            path = os.path.join(dirpath, filename)
            with open(path, encoding="utf-8", newline="") as handle:
                content = handle.read()
            if "{{" in content:
                leftovers.append(path)
    if leftovers:
        fail("unreplaced placeholders remain:\n  " + "\n  ".join(leftovers))

    print(f"created {destination} ({written} files)")
    print(f"  product      {args.name}")
    print(f"  bundle id    {args.bundle_id}")
    print(f"  package      Packages/{args.kit}")
    print(f"  app group    {values['{{APP_GROUP}}']}")
    print(f"  min iOS      {values['{{IOS_TARGET}}']}")
    print()
    print("Next:")
    print(f"  1. open {args.name}.xcodeproj and set the signing team")
    print(f"  2. bash {os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'scripts', 'verify.sh')} {destination}")
    print("  3. git init / first commit when the user asks for it")


if __name__ == "__main__":
    main()
