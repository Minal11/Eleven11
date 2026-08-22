#!/usr/bin/env python3
"""Generate the Eleven11 Xcode project, shared scheme, assets, and app icon."""

from __future__ import annotations

import struct
import zlib
from pathlib import Path

ROOT = Path("/workspace")

APP_SOURCES = [
    ("App", "Eleven11App.swift"),
    ("App", "RootView.swift"),
    ("App", "DeepLinkRouter.swift"),
    ("Models", "Affirmation.swift"),
    ("Models", "Eleven11Session.swift"),
    ("Persistence", "DataController.swift"),
    ("Services", "SettingsStore.swift"),
    ("Services", "WidgetDataSync.swift"),
    ("Notifications", "NotificationScheduler.swift"),
    ("Notifications", "NotificationPermissionService.swift"),
    ("Notifications", "NotificationDelegate.swift"),
    ("ViewModels", "TodayViewModel.swift"),
    ("ViewModels", "AffirmationsViewModel.swift"),
    ("ViewModels", "Eleven11ViewModel.swift"),
    ("Views/Today", "TodayView.swift"),
    ("Views/Affirmations", "AffirmationsView.swift"),
    ("Views/Affirmations", "AffirmationEditorView.swift"),
    ("Views/Affirmations", "AffirmationRowView.swift"),
    ("Views/Eleven11", "Eleven11SettingsView.swift"),
    ("Views/Eleven11", "Eleven11SessionView.swift"),
    ("Views/Settings", "SettingsView.swift"),
    ("Views/Components", "AffirmationCard.swift"),
    ("Views/Components", "SourceBadge.swift"),
    ("Views/Components", "FilterChip.swift"),
    ("Views/Components", "ElevenBackground.swift"),
    ("Views/Components", "GlassCard.swift"),
    ("Views/Components", "FavoriteButton.swift"),
    ("Views/Components", "FloatingAddButton.swift"),
    ("Views/Components", "RoseAccent.swift"),
]

SHARED_SOURCES = [
    "AppGroup.swift",
    "ElevenColor.swift",
    "ElevenTheme.swift",
    "UserSettings.swift",
    "AffirmationDTO.swift",
    "DefaultAffirmations.swift",
    "AffirmationSelectionService.swift",
    "WidgetSnapshot.swift",
]

WIDGET_SOURCES = [
    "Eleven11WidgetBundle.swift",
    "Eleven11Widget.swift",
    "WidgetTimelineProvider.swift",
    "WidgetViews.swift",
]


class IDs:
    def __init__(self) -> None:
        self.n = 1

    def next(self) -> str:
        # Xcode requires 24-character hexadecimal object IDs (96-bit).
        # Shorter IDs cause: "The project is damaged and cannot be opened due to a parse error."
        value = f"E1100000000000000000{self.n:04X}"
        if len(value) != 24:
            raise ValueError(f"PBX object ID must be 24 hex chars, got {len(value)}: {value}")
        self.n += 1
        return value


def write_png(path: Path, width: int, height: int, pixel) -> None:
    rows = []
    for y in range(height):
        row = bytearray(b"\x00")
        for x in range(width):
            row.extend(pixel(x, y))
        rows.append(bytes(row))
    raw = b"".join(rows)

    def chunk(tag: bytes, data: bytes) -> bytes:
        return (
            struct.pack(">I", len(data))
            + tag
            + data
            + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
        )

    ihdr = struct.pack(">IIBBBBB", width, height, 8, 6, 0, 0, 0)
    png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", ihdr) + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b"")
    path.write_bytes(png)


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def generate_icon(path: Path, size: int = 1024) -> None:
    top = (0xF2, 0xC6, 0xD3)
    mid = (0xC9, 0x6F, 0x8A)
    bottom = (0x3D, 0x29, 0x32)
    bar = (0xFF, 0xFB, 0xFC)

    def rounded_rect(px: float, py: float, x: float, y: float, w: float, h: float, r: float) -> bool:
        if px < x or px > x + w or py < y or py > y + h:
            return False
        cx = min(max(px, x + r), x + w - r)
        cy = min(max(py, y + r), y + h - r)
        if (px - cx) ** 2 + (py - cy) ** 2 <= r * r:
            return True
        return False

    scale = size / 1024
    bars = []
    bar_w, bar_h, radius = 92 * scale, 420 * scale, 46 * scale
    gap = 52 * scale
    colon_gap = 88 * scale
    start_x = (size - (4 * bar_w + 2 * gap + colon_gap)) / 2
    start_y = (size - bar_h) / 2 + 12 * scale
    x = start_x
    for i in range(4):
        bars.append((x, start_y, bar_w, bar_h, radius))
        x += bar_w + (colon_gap if i == 1 else gap)

    dot_r = 22 * scale
    colon_x = start_x + 2 * bar_w + gap + colon_gap / 2
    dots = [
        (colon_x, start_y + bar_h * 0.32),
        (colon_x, start_y + bar_h * 0.68),
    ]

    def pixel(x: int, y: int) -> bytes:
        t = y / (size - 1)
        if t < 0.45:
            u = t / 0.45
            r, g, b = (lerp(top[i], mid[i], u) for i in range(3))
        else:
            u = (t - 0.45) / 0.55
            r, g, b = (lerp(mid[i], bottom[i], u) for i in range(3))
        dx = x - size / 2
        dy = y - size / 2
        vignette = min(1.0, (dx * dx + dy * dy) ** 0.5 / (size * 0.72))
        r = lerp(r, bottom[0], vignette * 0.18)
        g = lerp(g, bottom[1], vignette * 0.18)
        b = lerp(b, bottom[2], vignette * 0.18)
        for bx, by, bw, bh, br in bars:
            if rounded_rect(x, y, bx, by, bw, bh, br):
                r, g, b = bar
                break
        else:
            for cx, cy in dots:
                if (x - cx) ** 2 + (y - cy) ** 2 <= dot_r * dot_r:
                    r, g, b = bar
                    break
        return bytes((int(r), int(g), int(b), 255))

    write_png(path, size, size, pixel)


def colorset(path: Path, light: tuple[str, str, str], dark: tuple[str, str, str] | None = None) -> None:
    path.mkdir(parents=True, exist_ok=True)
    colors = [
        {
            "idiom": "universal",
            "color": {
                "color-space": "srgb",
                "components": {"red": light[0], "green": light[1], "blue": light[2], "alpha": "1.000"},
            },
        }
    ]
    if dark:
        colors.append(
            {
                "idiom": "universal",
                "appearances": [{"appearance": "luminosity", "value": "dark"}],
                "color": {
                    "color-space": "srgb",
                    "components": {"red": dark[0], "green": dark[1], "blue": dark[2], "alpha": "1.000"},
                },
            }
        )
    import json

    (path / "Contents.json").write_text(
        json.dumps({"colors": colors, "info": {"author": "xcode", "version": 1}}, indent=2) + "\n"
    )


def write_assets() -> None:
    import json

    app_assets = ROOT / "Eleven11" / "Assets.xcassets"
    widget_assets = ROOT / "Eleven11Widget" / "Assets.xcassets"
    app_icon = app_assets / "AppIcon.appiconset"
    app_icon.mkdir(parents=True, exist_ok=True)
    generate_icon(app_icon / "AppIcon.png")
    (app_icon / "Contents.json").write_text(
        json.dumps(
            {
                "images": [
                    {
                        "filename": "AppIcon.png",
                        "idiom": "universal",
                        "platform": "ios",
                        "size": "1024x1024",
                    }
                ],
                "info": {"author": "xcode", "version": 1},
            },
            indent=2,
        )
        + "\n"
    )
    (app_assets / "Contents.json").write_text(
        json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n"
    )
    dusty = ("0.902", "0.435", "0.569")
    blush = ("1.000", "0.969", "0.976")
    plum = ("0.102", "0.071", "0.086")
    colorset(app_assets / "AccentColor.colorset", dusty, ("0.914", "0.604", "0.686"))
    colorset(app_assets / "LaunchBackground.colorset", blush, plum)

    widget_assets.mkdir(parents=True, exist_ok=True)
    (widget_assets / "Contents.json").write_text(
        json.dumps({"info": {"author": "xcode", "version": 1}}, indent=2) + "\n"
    )
    colorset(widget_assets / "AccentColor.colorset", dusty, ("0.914", "0.604", "0.686"))
    colorset(widget_assets / "WidgetBackground.colorset", blush, plum)


def pbx_build_file(file_ref: str, settings: str | None = None) -> str:
    if settings:
        return f"{{\n\t\t\tisa = PBXBuildFile;\n\t\t\tfileRef = {file_ref};\n\t\t\tsettings = {settings};\n\t\t}}"
    return f"{{\n\t\t\tisa = PBXBuildFile;\n\t\t\tfileRef = {file_ref};\n\t\t}}"


def generate_pbxproj() -> None:
    ids = IDs()
    objects: dict[str, str] = {}

    def add(kind: str, body: str) -> str:
        ident = ids.next()
        objects[ident] = body
        return ident

    app_source_refs: list[tuple[str, str, str]] = []  # id, group, filename
    for group, name in APP_SOURCES:
        ref = add(
            "file",
            f"{{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = sourcecode.swift;\n\t\t\tpath = {name};\n\t\t\tsourceTree = \"<group>\";\n\t\t}}",
        )
        app_source_refs.append((ref, group, name))

    shared_source_refs: list[tuple[str, str]] = []
    for name in SHARED_SOURCES:
        ref = add(
            "file",
            f"{{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = sourcecode.swift;\n\t\t\tpath = {name};\n\t\t\tsourceTree = \"<group>\";\n\t\t}}",
        )
        shared_source_refs.append((ref, name))

    widget_source_refs: list[tuple[str, str]] = []
    for name in WIDGET_SOURCES:
        ref = add(
            "file",
            f"{{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = sourcecode.swift;\n\t\t\tpath = {name};\n\t\t\tsourceTree = \"<group>\";\n\t\t}}",
        )
        widget_source_refs.append((ref, name))

    app_assets = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = folder.assetcatalog;\n\t\t\tpath = Assets.xcassets;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    app_privacy = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = text.xml;\n\t\t\tpath = PrivacyInfo.xcprivacy;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    app_plist = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = text.plist.xml;\n\t\t\tpath = Info.plist;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    app_entitlements = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = text.plist.entitlements;\n\t\t\tpath = Eleven11.entitlements;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    widget_assets = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = folder.assetcatalog;\n\t\t\tpath = Assets.xcassets;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    widget_plist = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = text.plist.xml;\n\t\t\tpath = Info.plist;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    widget_entitlements = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\tlastKnownFileType = text.plist.entitlements;\n\t\t\tpath = Eleven11Widget.entitlements;\n\t\t\tsourceTree = "<group>";\n\t\t}',
    )
    app_product = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\texplicitFileType = wrapper.application;\n\t\t\tincludeInIndex = 0;\n\t\t\tpath = Eleven11.app;\n\t\t\tsourceTree = BUILT_PRODUCTS_DIR;\n\t\t}',
    )
    widget_product = add(
        "file",
        '{\n\t\t\tisa = PBXFileReference;\n\t\t\texplicitFileType = "wrapper.app-extension";\n\t\t\tincludeInIndex = 0;\n\t\t\tpath = Eleven11Widget.appex;\n\t\t\tsourceTree = BUILT_PRODUCTS_DIR;\n\t\t}',
    )

    app_build_files = []
    widget_build_files = []
    for ref, _, _ in app_source_refs:
        app_build_files.append(add("build", pbx_build_file(ref)))
    for ref, _ in shared_source_refs:
        app_build_files.append(add("build", pbx_build_file(ref)))
        widget_build_files.append(add("build", pbx_build_file(ref)))
    for ref, _ in widget_source_refs:
        widget_build_files.append(add("build", pbx_build_file(ref)))

    app_assets_build = add("build", pbx_build_file(app_assets))
    app_privacy_build = add("build", pbx_build_file(app_privacy))
    widget_assets_build = add("build", pbx_build_file(widget_assets))
    widget_embed = add(
        "build",
        pbx_build_file(widget_product, "{ ATTRIBUTES = (RemoveHeadersOnCopy, ); }"),
    )

    def group(name: str, path: str | None, children: list[str]) -> str:
        kids = "".join(f"\n\t\t\t\t{child}," for child in children)
        path_line = f"\n\t\t\tpath = {path};" if path else ""
        name_line = f"\n\t\t\tname = {name};" if name != path else ""
        return add(
            "group",
            f"{{\n\t\t\tisa = PBXGroup;{name_line}\n\t\t\tchildren = ({kids}\n\t\t\t);{path_line}\n\t\t\tsourceTree = \"<group>\";\n\t\t}}",
        )

    grouped: dict[str, list[str]] = {}
    for ref, folder, _ in app_source_refs:
        grouped.setdefault(folder, []).append(ref)

    component_group = group("Components", "Components", grouped["Views/Components"])
    today_group = group("Today", "Today", grouped["Views/Today"])
    affirmations_group = group("Affirmations", "Affirmations", grouped["Views/Affirmations"])
    eleven_group = group("Eleven11", "Eleven11", grouped["Views/Eleven11"])
    settings_group = group("Settings", "Settings", grouped["Views/Settings"])
    views_group = group(
        "Views",
        "Views",
        [today_group, affirmations_group, eleven_group, settings_group, component_group],
    )
    app_folder = group("App", "App", grouped["App"])
    models_group = group("Models", "Models", grouped["Models"])
    persistence_group = group("Persistence", "Persistence", grouped["Persistence"])
    services_group = group("Services", "Services", grouped["Services"])
    notifications_group = group("Notifications", "Notifications", grouped["Notifications"])
    viewmodels_group = group("ViewModels", "ViewModels", grouped["ViewModels"])
    app_group = group(
        "Eleven11",
        "Eleven11",
        [
            app_folder,
            models_group,
            views_group,
            viewmodels_group,
            services_group,
            persistence_group,
            notifications_group,
            app_assets,
            app_privacy,
            app_plist,
            app_entitlements,
        ],
    )
    shared_group = group("Shared", "Shared", [ref for ref, _ in shared_source_refs])
    widget_group = group(
        "Eleven11Widget",
        "Eleven11Widget",
        [ref for ref, _ in widget_source_refs] + [widget_assets, widget_plist, widget_entitlements],
    )
    products_group = group("Products", None, [app_product, widget_product])
    root_group = group("Eleven11", None, [app_group, shared_group, widget_group, products_group])

    app_sources_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
        + "".join(f"\n\t\t\t\t{fid}," for fid in app_build_files)
        + '\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}',
    )
    widget_sources_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
        + "".join(f"\n\t\t\t\t{fid}," for fid in widget_build_files)
        + '\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}',
    )
    app_resources_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
        + f"\n\t\t\t\t{app_assets_build},\n\t\t\t\t{app_privacy_build},"
        + '\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}',
    )
    widget_resources_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = ("
        + f"\n\t\t\t\t{widget_assets_build},"
        + '\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}',
    )
    app_frameworks_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}",
    )
    widget_frameworks_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}",
    )
    embed_phase = add(
        "phase",
        "{\n\t\t\tisa = PBXCopyFilesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"\";\n\t\t\tdstSubfolderSpec = 13;\n\t\t\tfiles = ("
        + f"\n\t\t\t\t{widget_embed},"
        + '\n\t\t\t);\n\t\t\tname = "Embed Foundation Extensions";\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}',
    )

    project_debug = """{
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				CLANG_ENABLE_OBJC_WEAK = YES;
				CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
				CLANG_WARN_BOOL_CONVERSION = YES;
				CLANG_WARN_COMMA = YES;
				CLANG_WARN_CONSTANT_CONVERSION = YES;
				CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
				CLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
				CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
				CLANG_WARN_EMPTY_BODY = YES;
				CLANG_WARN_ENUM_CONVERSION = YES;
				CLANG_WARN_INFINITE_RECURSION = YES;
				CLANG_WARN_INT_CONVERSION = YES;
				CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
				CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
				CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
				CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
				CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
				CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
				CLANG_WARN_STRICT_PROTOTYPES = YES;
				CLANG_WARN_SUSPICIOUS_MOVE = YES;
				CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
				CLANG_WARN_UNREACHABLE_CODE = YES;
				CLANG_WARN__DUPLICATE_METHOD_MATCH = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = dwarf;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_TESTABILITY = YES;
				ENABLE_USER_SCRIPT_SANDBOXING = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_DYNAMIC_NO_PIC = NO;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_OPTIMIZATION_LEVEL = 0;
				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LOCALIZATION_PREFERS_STRING_CATALOGS = YES;
				MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;
				MTL_FAST_MATH = YES;
				ONLY_ACTIVE_ARCH = YES;
				SDKROOT = iphoneos;
				SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";
				SWIFT_OPTIMIZATION_LEVEL = "-Onone";
				SWIFT_VERSION = 5.0;
			};
			name = Debug;
		}"""
    project_release = project_debug.replace("name = Debug;", "name = Release;").replace(
        "DEBUG_INFORMATION_FORMAT = dwarf;",
        'DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";',
    ).replace("ENABLE_TESTABILITY = YES;", "ENABLE_NS_ASSERTIONS = NO;").replace(
        "GCC_OPTIMIZATION_LEVEL = 0;",
        "GCC_OPTIMIZATION_LEVEL = s;",
    ).replace(
        """				GCC_PREPROCESSOR_DEFINITIONS = (
					"DEBUG=1",
					"$(inherited)",
				);
""",
        "",
    ).replace("MTL_ENABLE_DEBUG_INFO = INCLUDE_SOURCE;", "MTL_ENABLE_DEBUG_INFO = NO;").replace(
        "ONLY_ACTIVE_ARCH = YES;\n", ""
    ).replace(
        'SWIFT_ACTIVE_COMPILATION_CONDITIONS = "DEBUG $(inherited)";\n\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-Onone";',
        'SWIFT_COMPILATION_MODE = wholemodule;\n\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = "-O";',
    )
    # The naive replace may have leftover DEBUG flags. Build release settings explicitly.
    project_release = """{
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_SEARCH_USER_PATHS = NO;
				ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS = YES;
				CLANG_ANALYZER_NONNULL = YES;
				CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION = YES_AGGRESSIVE;
				CLANG_CXX_LANGUAGE_STANDARD = "gnu++20";
				CLANG_ENABLE_MODULES = YES;
				CLANG_ENABLE_OBJC_ARC = YES;
				CLANG_ENABLE_OBJC_WEAK = YES;
				CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING = YES;
				CLANG_WARN_BOOL_CONVERSION = YES;
				CLANG_WARN_COMMA = YES;
				CLANG_WARN_CONSTANT_CONVERSION = YES;
				CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS = YES;
				CLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;
				CLANG_WARN_DOCUMENTATION_COMMENTS = YES;
				CLANG_WARN_EMPTY_BODY = YES;
				CLANG_WARN_ENUM_CONVERSION = YES;
				CLANG_WARN_INFINITE_RECURSION = YES;
				CLANG_WARN_INT_CONVERSION = YES;
				CLANG_WARN_NON_LITERAL_NULL_CONVERSION = YES;
				CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF = YES;
				CLANG_WARN_OBJC_LITERAL_CONVERSION = YES;
				CLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;
				CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER = YES;
				CLANG_WARN_RANGE_LOOP_ANALYSIS = YES;
				CLANG_WARN_STRICT_PROTOTYPES = YES;
				CLANG_WARN_SUSPICIOUS_MOVE = YES;
				CLANG_WARN_UNGUARDED_AVAILABILITY = YES_AGGRESSIVE;
				CLANG_WARN_UNREACHABLE_CODE = YES;
				CLANG_WARN__DUPLICATE_METHOD_MATCH = YES;
				COPY_PHASE_STRIP = NO;
				DEBUG_INFORMATION_FORMAT = "dwarf-with-dsym";
				ENABLE_NS_ASSERTIONS = NO;
				ENABLE_STRICT_OBJC_MSGSEND = YES;
				ENABLE_USER_SCRIPT_SANDBOXING = YES;
				GCC_C_LANGUAGE_STANDARD = gnu17;
				GCC_NO_COMMON_BLOCKS = YES;
				GCC_WARN_64_TO_32_BIT_CONVERSION = YES;
				GCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;
				GCC_WARN_UNDECLARED_SELECTOR = YES;
				GCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;
				GCC_WARN_UNUSED_FUNCTION = YES;
				GCC_WARN_UNUSED_VARIABLE = YES;
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LOCALIZATION_PREFERS_STRING_CATALOGS = YES;
				MTL_ENABLE_DEBUG_INFO = NO;
				MTL_FAST_MATH = YES;
				SDKROOT = iphoneos;
				SWIFT_COMPILATION_MODE = wholemodule;
				SWIFT_OPTIMIZATION_LEVEL = "-O";
				SWIFT_VERSION = 5.0;
				VALIDATE_PRODUCT = YES;
			};
			name = Release;
		}"""

    proj_debug_id = add("conf", project_debug)
    proj_release_id = add("conf", project_release)
    project_configs = add(
        "list",
        "{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = ("
        + f"\n\t\t\t\t{proj_debug_id},\n\t\t\t\t{proj_release_id},"
        + "\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}",
    )

    app_debug = """{
			isa = XCBuildConfiguration;
			buildSettings = {
				ALWAYS_EMBED_SWIFT_STANDARD_LIBRARIES = YES;
				ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				CODE_SIGN_ENTITLEMENTS = Eleven11/Eleven11.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				DEVELOPMENT_TEAM = "";
				ENABLE_PREVIEWS = YES;
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_FILE = Eleven11/Info.plist;
				INFOPLIST_KEY_CFBundleDisplayName = Eleven11;
				INFOPLIST_KEY_LSApplicationCategoryType = "public.app-category.lifestyle";
				INFOPLIST_KEY_UIApplicationSceneManifest_Generation = YES;
				INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents = YES;
				INFOPLIST_KEY_UILaunchScreen_Generation = YES;
				INFOPLIST_KEY_UISupportedInterfaceOrientations = UIInterfaceOrientationPortrait;
				INFOPLIST_KEY_UISupportedInterfaceOrientations_iPad = "UIInterfaceOrientationLandscapeLeft UIInterfaceOrientationLandscapeRight UIInterfaceOrientationPortrait UIInterfaceOrientationPortraitUpsideDown";
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.eleven11.app;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			};
			name = Debug;
		}"""
    app_release = app_debug.replace("name = Debug;", "name = Release;")
    app_debug_id = add("conf", app_debug)
    app_release_id = add("conf", app_release)
    app_configs = add(
        "list",
        "{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = ("
        + f"\n\t\t\t\t{app_debug_id},\n\t\t\t\t{app_release_id},"
        + "\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}",
    )

    widget_debug = """{
			isa = XCBuildConfiguration;
			buildSettings = {
				ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;
				ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME = WidgetBackground;
				CODE_SIGN_ENTITLEMENTS = Eleven11Widget/Eleven11Widget.entitlements;
				CODE_SIGN_STYLE = Automatic;
				CURRENT_PROJECT_VERSION = 1;
				DEVELOPMENT_TEAM = "";
				GENERATE_INFOPLIST_FILE = YES;
				INFOPLIST_FILE = Eleven11Widget/Info.plist;
				INFOPLIST_KEY_CFBundleDisplayName = Eleven11;
				INFOPLIST_KEY_NSHumanReadableCopyright = "";
				IPHONEOS_DEPLOYMENT_TARGET = 17.0;
				LD_RUNPATH_SEARCH_PATHS = (
					"$(inherited)",
					"@executable_path/Frameworks",
					"@executable_path/../../Frameworks",
				);
				MARKETING_VERSION = 1.0;
				PRODUCT_BUNDLE_IDENTIFIER = com.eleven11.app.widget;
				PRODUCT_NAME = "$(TARGET_NAME)";
				SKIP_INSTALL = YES;
				SUPPORTED_PLATFORMS = "iphoneos iphonesimulator";
				SUPPORTS_MACCATALYST = NO;
				SWIFT_EMIT_LOC_STRINGS = YES;
				SWIFT_VERSION = 5.0;
				TARGETED_DEVICE_FAMILY = 1;
			};
			name = Debug;
		}"""
    widget_release = widget_debug.replace("name = Debug;", "name = Release;")
    widget_debug_id = add("conf", widget_debug)
    widget_release_id = add("conf", widget_release)
    widget_configs = add(
        "list",
        "{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = ("
        + f"\n\t\t\t\t{widget_debug_id},\n\t\t\t\t{widget_release_id},"
        + "\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}",
    )

    widget_target = add(
        "target",
        "{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = "
        + widget_configs
        + ';\n\t\t\tbuildPhases = ('
        + f"\n\t\t\t\t{widget_sources_phase},\n\t\t\t\t{widget_frameworks_phase},\n\t\t\t\t{widget_resources_phase},"
        + '\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = (\n\t\t\t);\n\t\t\tname = Eleven11Widget;\n\t\t\tproductName = Eleven11Widget;\n\t\t\tproductReference = '
        + widget_product
        + ';\n\t\t\tproductType = "com.apple.product-type.app-extension";\n\t\t}',
    )
    container_proxy = add(
        "proxy",
        "{\n\t\t\tisa = PBXContainerItemProxy;\n\t\t\tcontainerPortal = PROJECT_ID;\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = "
        + widget_target
        + ';\n\t\t\tremoteInfo = Eleven11Widget;\n\t\t}',
    )
    target_dep = add(
        "dep",
        "{\n\t\t\tisa = PBXTargetDependency;\n\t\t\ttarget = "
        + widget_target
        + ";\n\t\t\ttargetProxy = "
        + container_proxy
        + ";\n\t\t}",
    )
    app_target = add(
        "target",
        "{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = "
        + app_configs
        + ';\n\t\t\tbuildPhases = ('
        + f"\n\t\t\t\t{app_sources_phase},\n\t\t\t\t{app_frameworks_phase},\n\t\t\t\t{app_resources_phase},\n\t\t\t\t{embed_phase},"
        + '\n\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = ('
        + f"\n\t\t\t\t{target_dep},"
        + '\n\t\t\t);\n\t\t\tname = Eleven11;\n\t\t\tproductName = Eleven11;\n\t\t\tproductReference = '
        + app_product
        + ';\n\t\t\tproductType = "com.apple.product-type.application";\n\t\t}',
    )

    project_id = add(
        "project",
        "{\n\t\t\tisa = PBXProject;\n\t\t\tattributes = {\n\t\t\t\tBuildIndependentTargetsInParallel = 1;\n\t\t\t\tLastSwiftUpdateCheck = 1540;\n\t\t\t\tLastUpgradeCheck = 1540;\n\t\t\t\tTargetAttributes = {\n\t\t\t\t\t"
        + app_target
        + " = {\n\t\t\t\t\t\tCreatedOnToolsVersion = 15.4;\n\t\t\t\t\t};\n\t\t\t\t\t"
        + widget_target
        + " = {\n\t\t\t\t\t\tCreatedOnToolsVersion = 15.4;\n\t\t\t\t\t};\n\t\t\t\t};\n\t\t\t};\n\t\t\tbuildConfigurationList = "
        + project_configs
        + ';\n\t\t\tcompatibilityVersion = "Xcode 14.0";\n\t\t\tdevelopmentRegion = en;\n\t\t\thasScannedForEncodings = 0;\n\t\t\tknownRegions = (\n\t\t\t\ten,\n\t\t\t\tBase,\n\t\t\t);\n\t\t\tmainGroup = '
        + root_group
        + ";\n\t\t\tproductRefGroup = "
        + products_group
        + ";\n\t\t\tprojectDirPath = \"\";\n\t\t\tprojectRoot = \"\";\n\t\t\ttargets = ("
        + f"\n\t\t\t\t{app_target},\n\t\t\t\t{widget_target},"
        + "\n\t\t\t);\n\t\t}",
    )
    objects[container_proxy] = objects[container_proxy].replace("PROJECT_ID", project_id)

    # Reorder objects into Xcode-like sections
    sections = {
        "PBXBuildFile": [],
        "PBXContainerItemProxy": [],
        "PBXCopyFilesBuildPhase": [],
        "PBXFileReference": [],
        "PBXFrameworksBuildPhase": [],
        "PBXGroup": [],
        "PBXNativeTarget": [],
        "PBXProject": [],
        "PBXResourcesBuildPhase": [],
        "PBXSourcesBuildPhase": [],
        "PBXTargetDependency": [],
        "XCBuildConfiguration": [],
        "XCConfigurationList": [],
    }
    for ident, body in objects.items():
        isa = body.split("isa = ")[1].split(";")[0].strip()
        sections[isa].append((ident, body))

    out = ["// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {\n\t};\n\tobjectVersion = 56;\n\tobjects = {\n"]
    for section, items in sections.items():
        if not items:
            continue
        out.append(f"\n/* Begin {section} section */\n")
        for ident, body in items:
            # OpenStep dictionaries used as values must end with `};`
            out.append(f"\t\t{ident} /* item */ = {body};\n")
        out.append(f"/* End {section} section */\n")
    out.append(f"\t}};\n\trootObject = {project_id} /* Project object */;\n}}\n")

    project_dir = ROOT / "Eleven11.xcodeproj"
    project_dir.mkdir(parents=True, exist_ok=True)
    (project_dir / "project.pbxproj").write_text("".join(out))

    workspace = project_dir / "project.xcworkspace"
    workspace.mkdir(parents=True, exist_ok=True)
    (workspace / "contents.xcworkspacedata").write_text(
        """<?xml version="1.0" encoding="UTF-8"?>
<Workspace
   version = "1.0">
   <FileRef
      location = "self:">
   </FileRef>
</Workspace>
"""
    )

    schemes = project_dir / "xcshareddata" / "xcschemes"
    schemes.mkdir(parents=True, exist_ok=True)
    (schemes / "Eleven11.xcscheme").write_text(
        f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1540"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{app_target}"
               BuildableName = "Eleven11.app"
               BlueprintName = "Eleven11"
               ReferencedContainer = "container:Eleven11.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES"
      shouldAutocreateTestPlan = "YES">
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target}"
            BuildableName = "Eleven11.app"
            BlueprintName = "Eleven11"
            ReferencedContainer = "container:Eleven11.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target}"
            BuildableName = "Eleven11.app"
            BlueprintName = "Eleven11"
            ReferencedContainer = "container:Eleven11.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""
    )
    print(f"Generated project with app target {app_target} widget {widget_target}")


def main() -> None:
    write_assets()
    generate_pbxproj()


if __name__ == "__main__":
    main()
