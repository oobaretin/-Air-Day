#!/usr/bin/env python3
import os
import uuid
from pathlib import Path

DEVELOPMENT_TEAM = os.environ.get("AIRDAY_DEVELOPMENT_TEAM", "CUQHSM7ZW4")
SIGNING_SETTINGS = {
    "CODE_SIGN_STYLE": "Automatic",
    "DEVELOPMENT_TEAM": DEVELOPMENT_TEAM,
}


def uid():
    return uuid.uuid4().hex[:24].upper()


def main():
    root = Path(__file__).resolve().parents[1]
    app_swift = sorted((root / "AirDay").rglob("*.swift"))
    widget_swift = sorted((root / "AirDayWidget").rglob("*.swift"))

    PROJ = "2A1B2C3D4E5F678901234567"
    ids: dict[str, str] = {}

    def fid(path: str) -> str:
        if path not in ids:
            ids[path] = uid()
        return ids[path]

    APP_TARGET = uid()
    WIDGET_TARGET = uid()
    APP_PRODUCT = uid()
    WIDGET_PRODUCT = uid()
    APP_SOURCES = uid()
    WIDGET_SOURCES = uid()
    APP_FRAMEWORKS = uid()
    WIDGET_FRAMEWORKS = uid()
    APP_RESOURCES = uid()
    WIDGET_RESOURCES = uid()
    EMBED_PHASE = uid()
    EMBED_BUILD_PHASE = uid()
    PKG_DEP_APP = uid()
    PKG_DEP_WIDGET = uid()
    DEP_WIDGET = uid()
    DEP_WIDGET_PROXY = uid()
    APP_CONFIG_LIST = uid()
    WIDGET_CONFIG_LIST = uid()
    PROJ_CONFIG_LIST = uid()
    CORE_PKG = uid()
    PKG_PROD = uid()
    MAIN = uid()
    AIRDAY_GROUP = uid()
    WIDGET_GROUP = uid()
    RES_GROUP = uid()
    products_gid = uid()

    PROJ_DBG = uid()
    PROJ_REL = uid()
    APP_DBG = uid()
    APP_REL = uid()
    WIDGET_DBG = uid()
    WIDGET_REL = uid()

    assets = fid("AirDay/Resources/Assets.xcassets")
    info_app = fid("AirDay/Resources/Info.plist")
    ent_app = fid("AirDay/AirDay.entitlements")
    info_widget = fid("AirDayWidget/Info.plist")
    ent_widget = fid("AirDayWidget/AirDayWidget.entitlements")
    storekit = fid("Configuration.storekit")

    o: list[str] = []
    o.append("// !$*UTF8*$!")
    o.append("{")
    o.append("\tarchiveVersion = 1;")
    o.append("\tclasses = {};")
    o.append("\tobjectVersion = 60;")
    o.append("\tobjects = {")

    o.append(
        f"\t\t{EMBED_PHASE} /* AirDayWidget.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {WIDGET_PRODUCT} /* AirDayWidget.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};"
    )
    o.append(
        f"\t\t{PKG_DEP_APP} /* AirDayCore in Frameworks */ = {{isa = PBXBuildFile; productRef = {PKG_PROD} /* AirDayCore */; }};"
    )
    o.append(
        f"\t\t{PKG_DEP_WIDGET} /* AirDayCore in Frameworks */ = {{isa = PBXBuildFile; productRef = {PKG_PROD} /* AirDayCore */; }};"
    )

    for p in app_swift:
        rel = p.relative_to(root).as_posix()
        o.append(
            f"\t\t{fid(rel + 'build')} /* {p.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid(rel)} /* {p.name} */; }};"
        )
    for p in widget_swift:
        rel = p.relative_to(root).as_posix()
        o.append(
            f"\t\t{fid(rel + 'build')} /* {p.name} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid(rel)} /* {p.name} */; }};"
        )

    o.append(
        f"\t\t{fid('assetsbuild')} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {assets} /* Assets.xcassets */; }};"
    )

    o.append(
        f"\t\t{APP_PRODUCT} /* AirDay.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = AirDay.app; sourceTree = BUILT_PRODUCTS_DIR; }};"
    )
    o.append(
        f"\t\t{WIDGET_PRODUCT} /* AirDayWidget.appex */ = {{isa = PBXFileReference; explicitFileType = \"wrapper.app-extension\"; includeInIndex = 0; path = AirDayWidget.appex; sourceTree = BUILT_PRODUCTS_DIR; }};"
    )
    o.append(
        f"\t\t{assets} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = AirDay/Resources/Assets.xcassets; sourceTree = SOURCE_ROOT; }};"
    )
    o.append(
        f"\t\t{info_app} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = AirDay/Resources/Info.plist; sourceTree = SOURCE_ROOT; }};"
    )
    o.append(
        f"\t\t{ent_app} /* AirDay.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = AirDay/AirDay.entitlements; sourceTree = SOURCE_ROOT; }};"
    )
    o.append(
        f"\t\t{info_widget} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = AirDayWidget/Info.plist; sourceTree = SOURCE_ROOT; }};"
    )
    o.append(
        f"\t\t{ent_widget} /* AirDayWidget.entitlements */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.entitlements; path = AirDayWidget/AirDayWidget.entitlements; sourceTree = SOURCE_ROOT; }};"
    )
    o.append(
        f"\t\t{storekit} /* Configuration.storekit */ = {{isa = PBXFileReference; lastKnownFileType = text; path = Configuration.storekit; sourceTree = SOURCE_ROOT; }};"
    )

    for p in app_swift + widget_swift:
        rel = p.relative_to(root).as_posix()
        o.append(
            f"\t\t{fid(rel)} /* {p.name} */ = {{isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = {rel}; sourceTree = SOURCE_ROOT; }};"
        )

    o.append(
        f"\t\t{APP_FRAMEWORKS} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = ({PKG_DEP_APP} /* AirDayCore in Frameworks */, ); runOnlyForDeploymentPostprocessing = 0; }};"
    )
    o.append(
        f"\t\t{WIDGET_FRAMEWORKS} /* Frameworks */ = {{isa = PBXFrameworksBuildPhase; buildActionMask = 2147483647; files = ({PKG_DEP_WIDGET} /* AirDayCore in Frameworks */, ); runOnlyForDeploymentPostprocessing = 0; }};"
    )

    def src_list(files):
        return ", ".join(
            f"{fid(p.relative_to(root).as_posix() + 'build')} /* {p.name} in Sources */"
            for p in files
        )

    def file_refs(files):
        return ", ".join(
            f"{fid(p.relative_to(root).as_posix())} /* {p.name} */" for p in files
        )

    o.append(
        f"\t\t{EMBED_BUILD_PHASE} /* Embed Foundation Extensions */ = {{isa = PBXCopyFilesBuildPhase; buildActionMask = 2147483647; dstPath = \"\"; dstSubfolderSpec = 13; files = ({EMBED_PHASE} /* AirDayWidget.appex in Embed Foundation Extensions */, ); name = \"Embed Foundation Extensions\"; runOnlyForDeploymentPostprocessing = 0; }};"
    )
    o.append(
        f"\t\t{APP_SOURCES} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({src_list(app_swift)}, ); runOnlyForDeploymentPostprocessing = 0; }};"
    )
    o.append(
        f"\t\t{WIDGET_SOURCES} /* Sources */ = {{isa = PBXSourcesBuildPhase; buildActionMask = 2147483647; files = ({src_list(widget_swift)}, ); runOnlyForDeploymentPostprocessing = 0; }};"
    )
    o.append(
        f"\t\t{APP_RESOURCES} /* Resources */ = {{isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = ({fid('assetsbuild')} /* Assets.xcassets in Resources */, ); runOnlyForDeploymentPostprocessing = 0; }};"
    )
    o.append(
        f"\t\t{WIDGET_RESOURCES} /* Resources */ = {{isa = PBXResourcesBuildPhase; buildActionMask = 2147483647; files = (); runOnlyForDeploymentPostprocessing = 0; }};"
    )

    o.append(
        f"\t\t{DEP_WIDGET_PROXY} /* PBXContainerItemProxy */ = {{isa = PBXContainerItemProxy; containerPortal = {PROJ} /* Project object */; proxyType = 1; remoteGlobalIDString = {WIDGET_TARGET}; remoteInfo = AirDayWidget; }};"
    )
    o.append(
        f"\t\t{DEP_WIDGET} /* PBXTargetDependency */ = {{isa = PBXTargetDependency; target = {WIDGET_TARGET} /* AirDayWidget */; targetProxy = {DEP_WIDGET_PROXY} /* PBXContainerItemProxy */; }};"
    )

    o.append(
        f"\t\t{APP_TARGET} /* AirDay */ = {{isa = PBXNativeTarget; buildConfigurationList = {APP_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"AirDay\" */; buildPhases = ({APP_SOURCES} /* Sources */, {APP_FRAMEWORKS} /* Frameworks */, {APP_RESOURCES} /* Resources */, {EMBED_BUILD_PHASE} /* Embed Foundation Extensions */, ); buildRules = (); dependencies = ({DEP_WIDGET} /* PBXTargetDependency */, ); name = AirDay; packageProductDependencies = ({PKG_PROD} /* AirDayCore */, ); productName = AirDay; productReference = {APP_PRODUCT} /* AirDay.app */; productType = \"com.apple.product-type.application\"; }};"
    )
    o.append(
        f"\t\t{WIDGET_TARGET} /* AirDayWidget */ = {{isa = PBXNativeTarget; buildConfigurationList = {WIDGET_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"AirDayWidget\" */; buildPhases = ({WIDGET_SOURCES} /* Sources */, {WIDGET_FRAMEWORKS} /* Frameworks */, {WIDGET_RESOURCES} /* Resources */, ); buildRules = (); dependencies = (); name = AirDayWidget; packageProductDependencies = ({PKG_PROD} /* AirDayCore */, ); productName = AirDayWidget; productReference = {WIDGET_PRODUCT} /* AirDayWidget.appex */; productType = \"com.apple.product-type.app-extension\"; }};"
    )

    o.append(
        f"\t\t{products_gid} /* Products */ = {{isa = PBXGroup; children = ({APP_PRODUCT} /* AirDay.app */, {WIDGET_PRODUCT} /* AirDayWidget.appex */, ); name = Products; sourceTree = \"<group>\"; }};"
    )
    o.append(
        f"\t\t{RES_GROUP} /* Resources */ = {{isa = PBXGroup; children = ({assets} /* Assets.xcassets */, {info_app} /* Info.plist */, ); path = Resources; sourceTree = \"<group>\"; }};"
    )
    o.append(
        f"\t\t{AIRDAY_GROUP} /* AirDay */ = {{isa = PBXGroup; children = ({file_refs(app_swift)}, {ent_app} /* AirDay.entitlements */, {RES_GROUP} /* Resources */, ); name = AirDay; sourceTree = \"<group>\"; }};"
    )
    o.append(
        f"\t\t{WIDGET_GROUP} /* AirDayWidget */ = {{isa = PBXGroup; children = ({file_refs(widget_swift)}, {ent_widget} /* AirDayWidget.entitlements */, {info_widget} /* Info.plist */, ); name = AirDayWidget; sourceTree = \"<group>\"; }};"
    )
    o.append(
        f"\t\t{MAIN} = {{isa = PBXGroup; children = ({AIRDAY_GROUP} /* AirDay */, {WIDGET_GROUP} /* AirDayWidget */, {storekit} /* Configuration.storekit */, {products_gid} /* Products */, ); sourceTree = \"<group>\"; }};"
    )

    o.append(
        f"\t\t{PROJ} /* Project object */ = {{isa = PBXProject; attributes = {{BuildIndependentTargetsInParallel = 1; LastSwiftUpdateCheck = 1600; LastUpgradeCheck = 1600; }}; buildConfigurationList = {PROJ_CONFIG_LIST} /* Build configuration list for PBXProject \"AirDay\" */; compatibilityVersion = \"Xcode 15.0\"; developmentRegion = en; hasScannedForEncodings = 0; knownRegions = (en, Base, ); mainGroup = {MAIN}; packageReferences = ({CORE_PKG} /* XCLocalSwiftPackageReference \"../AirDayCore\" */, ); productRefGroup = {products_gid} /* Products */; projectDirPath = \"\"; projectRoot = \"\"; targets = ({APP_TARGET} /* AirDay */, {WIDGET_TARGET} /* AirDayWidget */, ); }};"
    )

    o.append(
        f"\t\t{CORE_PKG} /* XCLocalSwiftPackageReference \"../AirDayCore\" */ = {{isa = XCLocalSwiftPackageReference; relativePath = ../AirDayCore; }};"
    )
    o.append(
        f"\t\t{PKG_PROD} /* AirDayCore */ = {{isa = XCSwiftPackageProductDependency; package = {CORE_PKG} /* XCLocalSwiftPackageReference \"../AirDayCore\" */; productName = AirDayCore; }};"
    )

    common = {
        "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
        "SWIFT_VERSION": "5.0",
        "TARGETED_DEVICE_FAMILY": "1",
    }

    def escape(v: str) -> str:
        if v.startswith("$(") or v.startswith("-") or " " in v or "/" in v:
            return f'"{v}"'
        return v

    def add_cfg(cid, name, settings):
        body = " ".join(f"{k} = {escape(str(v))};" for k, v in settings.items())
        o.append(
            f"\t\t{cid} /* {name} */ = {{isa = XCBuildConfiguration; buildSettings = {{{body}}}; name = {name}; }};"
        )

    add_cfg(
        PROJ_DBG,
        "Debug",
        {
            "ALWAYS_SEARCH_USER_PATHS": "NO",
            "CLANG_ENABLE_MODULES": "YES",
            "COPY_PHASE_STRIP": "NO",
            "DEBUG_INFORMATION_FORMAT": "dwarf",
            "ENABLE_TESTABILITY": "YES",
            "ONLY_ACTIVE_ARCH": "YES",
            "SDKROOT": "iphoneos",
            "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
            **common,
        },
    )
    add_cfg(
        PROJ_REL,
        "Release",
        {
            "ALWAYS_SEARCH_USER_PATHS": "NO",
            "CLANG_ENABLE_MODULES": "YES",
            "COPY_PHASE_STRIP": "NO",
            "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
            "SDKROOT": "iphoneos",
            "SWIFT_COMPILATION_MODE": "wholemodule",
            **common,
        },
    )
    app_common = {
        **common,
        **SIGNING_SETTINGS,
        "CODE_SIGN_ENTITLEMENTS": "AirDay/AirDay.entitlements",
        "CURRENT_PROJECT_VERSION": "1",
        "GENERATE_INFOPLIST_FILE": "NO",
        "INFOPLIST_FILE": "AirDay/Resources/Info.plist",
        "LD_RUNPATH_SEARCH_PATHS": "$(inherited) @executable_path/Frameworks",
        "MARKETING_VERSION": "1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": "com.airday.app",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
    }
    add_cfg(APP_DBG, "Debug", app_common)
    add_cfg(APP_REL, "Release", app_common)

    widget_common = {
        **common,
        **SIGNING_SETTINGS,
        "CODE_SIGN_ENTITLEMENTS": "AirDayWidget/AirDayWidget.entitlements",
        "CURRENT_PROJECT_VERSION": "1",
        "GENERATE_INFOPLIST_FILE": "NO",
        "INFOPLIST_FILE": "AirDayWidget/Info.plist",
        "LD_RUNPATH_SEARCH_PATHS": "$(inherited) @executable_path/Frameworks @executable_path/../../Frameworks",
        "MARKETING_VERSION": "1.0",
        "PRODUCT_BUNDLE_IDENTIFIER": "com.airday.app.widget",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SKIP_INSTALL": "YES",
    }
    add_cfg(WIDGET_DBG, "Debug", widget_common)
    add_cfg(WIDGET_REL, "Release", widget_common)

    o.append(
        f"\t\t{PROJ_CONFIG_LIST} /* Build configuration list for PBXProject \"AirDay\" */ = {{isa = XCConfigurationList; buildConfigurations = ({PROJ_DBG} /* Debug */, {PROJ_REL} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};"
    )
    o.append(
        f"\t\t{APP_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"AirDay\" */ = {{isa = XCConfigurationList; buildConfigurations = ({APP_DBG} /* Debug */, {APP_REL} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};"
    )
    o.append(
        f"\t\t{WIDGET_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"AirDayWidget\" */ = {{isa = XCConfigurationList; buildConfigurations = ({WIDGET_DBG} /* Debug */, {WIDGET_REL} /* Release */, ); defaultConfigurationIsVisible = 0; defaultConfigurationName = Release; }};"
    )

    o.append("\t};")
    o.append(f"\trootObject = {PROJ} /* Project object */;")
    o.append("}")

    out = root / "AirDay.xcodeproj" / "project.pbxproj"
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text("\n".join(o) + "\n")
    print("Wrote", out)

    import re

    def patch_scheme_targets(text: str) -> str:
        text = re.sub(
            r'(BlueprintIdentifier = )"[A-F0-9]+"(\s+BuildableName = "AirDay\.app")',
            rf'\1"{APP_TARGET}"\2',
            text,
        )
        text = re.sub(
            r'(BlueprintIdentifier = )"[A-F0-9]+"(\s+BuildableName = "AirDayWidget\.appex")',
            rf'\1"{WIDGET_TARGET}"\2',
            text,
        )
        return text

    for scheme_name in ("AirDay.xcscheme", "AirDayWidget.xcscheme"):
        scheme_path = root / "AirDay.xcodeproj" / "xcshareddata" / "xcschemes" / scheme_name
        if scheme_path.exists():
            scheme_path.write_text(patch_scheme_targets(scheme_path.read_text()))
    print("Updated scheme targets", APP_TARGET, WIDGET_TARGET)


if __name__ == "__main__":
    main()