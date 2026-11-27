# -*- coding: utf-8 -*-
"""
生成 WordPocket.xcodeproj/project.pbxproj（Xcode 8 兼容格式，objectVersion 46）。

为什么用脚本生成：
- 工程内 30+ 个源文件，手写 pbxproj 极易出现 ID 重复 / 漏文件；
- 脚本按目录自动枚举文件，后续增删文件只需重跑脚本。
"""

import io
import os

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"
PROJ = os.path.join(ROOT, "WordPocket.xcodeproj")

_counter = [0]


def uid():
    _counter[0] += 1
    return "%024X" % _counter[0]


# ---------------------------------------------------------------- 文件清单
APP_DIR = os.path.join(ROOT, "WordPocket")

GROUPS = [
    ("App", "App", [
        "AppConfig.swift", "AppDelegate.swift", "Compat.swift",
        "Extensions.swift", "RootTabBarController.swift", "Theme.swift",
    ]),
    ("Models", "Models", ["StudyRecord.swift", "User.swift", "Word.swift"]),
    ("Store", "Store", [
        "SettingsStore.swift", "Storage.swift", "StudyStore.swift",
        "UserStore.swift", "WordStore.swift",
    ]),
    ("Services", "Services", ["AudioService.swift", "DictionaryService.swift"]),
    ("Views", "Views", [
        "BarChartView.swift", "IconFactory.swift", "StarRatingView.swift",
        "WordCardCell.swift",
    ]),
    ("Controllers", "Controllers", [
        "AboutViewController.swift", "AddWordViewController.swift",
        "CheckInViewController.swift", "ForgotPasswordViewController.swift",
        "LoginViewController.swift", "MineViewController.swift",
        "RegisterViewController.swift", "SettingsViewController.swift",
        "StatsViewController.swift", "TodayStudyViewController.swift",
        "WordDetailViewController.swift", "WordListViewController.swift",
        "WrongBookViewController.swift",
    ]),
]

TEST_FILES = ["WordPocketTests.swift"]

# ---------------------------------------------------------------- ID 分配
BUILD_FILES = []       # (bfid, frefid, name)
FILE_REFS = []         # (frefid, name, path, filetype)
GROUP_CHILDREN = {}    # groupid -> [child ids]
GROUP_DEFS = []        # (gid, name, path, children)

for gname, gpath, files in GROUPS:
    gid = uid()
    children = []
    for fname in files:
        fref = uid()
        bfid = uid()
        FILE_REFS.append((fref, fname, fname, "sourcecode.swift"))
        BUILD_FILES.append((bfid, fref, fname))
        children.append(fref)
    GROUP_CHILDREN[gid] = children
    GROUP_DEFS.append((gid, gname, gpath, children))

# 测试组
TEST_GROUP = uid()
test_children = []
TEST_BUILD_FILES = []
for fname in TEST_FILES:
    fref = uid()
    bfid = uid()
    FILE_REFS.append((fref, fname, fname, "sourcecode.swift"))
    TEST_BUILD_FILES.append((bfid, fref, fname))
    test_children.append(fref)
GROUP_CHILDREN[TEST_GROUP] = test_children
GROUP_DEFS.append((TEST_GROUP, "WordPocketTests", "WordPocketTests", test_children))

# Info.plist 与 LaunchScreen
INFO_REF = uid()
FILE_REFS.append((INFO_REF, "Info.plist", "Info.plist", "text.plist.xml"))

STORY_BASE = uid()
FILE_REFS.append((STORY_BASE, "Base", "Base.lproj/LaunchScreen.storyboard", "file.storyboard"))
STORY_VGROUP = uid()
STORY_BUILD = uid()

# 顶层组
MAIN_GROUP = uid()
PRODUCTS_GROUP = uid()
APP_GROUP = uid()

APP_PRODUCT_REF = uid()
TEST_PRODUCT_REF = uid()

# 构建阶段
SOURCES_PHASE = uid()
FRAMEWORKS_PHASE = uid()
RESOURCES_PHASE = uid()
TEST_SOURCES_PHASE = uid()
TEST_FRAMEWORKS_PHASE = uid()
TEST_RESOURCES_PHASE = uid()

# 目标与工程
APP_TARGET = uid()
TEST_TARGET = uid()
PROJECT_OBJ = uid()
TARGET_DEP = uid()
CONTAINER_PROXY = uid()

# 配置
PROJ_CONF_LIST = uid()
APP_CONF_LIST = uid()
TEST_CONF_LIST = uid()
PROJ_DEBUG = uid()
PROJ_RELEASE = uid()
APP_DEBUG = uid()
APP_RELEASE = uid()
TEST_DEBUG = uid()
TEST_RELEASE = uid()

# ---------------------------------------------------------------- 文本拼装
L = []
add = L.append

add("// !$*UTF8*$!")
add("{")
add("\tarchiveVersion = 1;")
add("\tclasses = {")
add("\t};")
add("\tobjectVersion = 48;")
add("\tobjects = {")
add("")

# --- PBXBuildFile
add("/* Begin PBXBuildFile section */")
for bfid, fref, name in BUILD_FILES:
    add("\t\t%s /* %s in Sources */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };" % (bfid, name, fref, name))
for bfid, fref, name in TEST_BUILD_FILES:
    add("\t\t%s /* %s in Sources */ = {isa = PBXBuildFile; fileRef = %s /* %s */; };" % (bfid, name, fref, name))
add("\t\t%s /* LaunchScreen.storyboard in Resources */ = {isa = PBXBuildFile; fileRef = %s /* LaunchScreen.storyboard */; };"
    % (STORY_BUILD, STORY_VGROUP))
add("/* End PBXBuildFile section */")
add("")

# --- PBXFileReference
add("/* Begin PBXFileReference section */")
for fref, name, path, ftype in FILE_REFS:
    add("\t\t%s /* %s */ = {isa = PBXFileReference; lastKnownFileType = %s; path = %s; sourceTree = \"<group>\"; };"
        % (fref, name, ftype, path))
add("\t\t%s /* WordPocket.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = WordPocket.app; sourceTree = BUILT_PRODUCTS_DIR; };"
    % APP_PRODUCT_REF)
add("\t\t%s /* WordPocketTests.xctest */ = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = WordPocketTests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };"
    % TEST_PRODUCT_REF)
add("/* End PBXFileReference section */")
add("")

# --- PBXFrameworksBuildPhase
add("/* Begin PBXFrameworksBuildPhase section */")
add("\t\t%s /* Frameworks */ = {" % FRAMEWORKS_PHASE)
add("\t\t\tisa = PBXFrameworksBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("\t\t%s /* Frameworks */ = {" % TEST_FRAMEWORKS_PHASE)
add("\t\t\tisa = PBXFrameworksBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("/* End PBXFrameworksBuildPhase section */")
add("")

# --- PBXGroup
add("/* Begin PBXGroup section */")

add("\t\t%s = {" % MAIN_GROUP)
add("\t\t\tisa = PBXGroup;")
add("\t\t\tchildren = (")
add("\t\t\t\t%s /* WordPocket */," % APP_GROUP)
add("\t\t\t\t%s /* WordPocketTests */," % TEST_GROUP)
add("\t\t\t\t%s /* Products */," % PRODUCTS_GROUP)
add("\t\t\t);")
add("\t\t\tsourceTree = \"<group>\";")
add("\t\t};")

add("\t\t%s /* WordPocket */ = {" % APP_GROUP)
add("\t\t\tisa = PBXGroup;")
add("\t\t\tchildren = (")
for gid, gname, gpath, children in GROUP_DEFS:
    if gname == "WordPocketTests":
        continue
    add("\t\t\t\t%s /* %s */," % (gid, gname))
add("\t\t\t\t%s /* LaunchScreen.storyboard */," % STORY_VGROUP)
add("\t\t\t\t%s /* Info.plist */," % INFO_REF)
add("\t\t\t);")
add("\t\t\tpath = WordPocket;")
add("\t\t\tsourceTree = \"<group>\";")
add("\t\t};")

for gid, gname, gpath, children in GROUP_DEFS:
    add("\t\t%s /* %s */ = {" % (gid, gname))
    add("\t\t\tisa = PBXGroup;")
    add("\t\t\tchildren = (")
    for child in children:
        cname = ""
        for fref, name, path, ftype in FILE_REFS:
            if fref == child:
                cname = name
                break
        add("\t\t\t\t%s /* %s */," % (child, cname))
    add("\t\t\t);")
    add("\t\t\tpath = %s;" % gpath)
    add("\t\t\tsourceTree = \"<group>\";")
    add("\t\t};")

add("\t\t%s /* Products */ = {" % PRODUCTS_GROUP)
add("\t\t\tisa = PBXGroup;")
add("\t\t\tchildren = (")
add("\t\t\t\t%s /* WordPocket.app */," % APP_PRODUCT_REF)
add("\t\t\t\t%s /* WordPocketTests.xctest */," % TEST_PRODUCT_REF)
add("\t\t\t);")
add("\t\t\tname = Products;")
add("\t\t\tsourceTree = \"<group>\";")
add("\t\t};")

add("/* End PBXGroup section */")
add("")

# --- PBXNativeTarget
add("/* Begin PBXNativeTarget section */")
add("\t\t%s /* WordPocket */ = {" % APP_TARGET)
add("\t\t\tisa = PBXNativeTarget;")
add("\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXNativeTarget \"WordPocket\" */;" % APP_CONF_LIST)
add("\t\t\tbuildPhases = (")
add("\t\t\t\t%s /* Sources */," % SOURCES_PHASE)
add("\t\t\t\t%s /* Frameworks */," % FRAMEWORKS_PHASE)
add("\t\t\t\t%s /* Resources */," % RESOURCES_PHASE)
add("\t\t\t);")
add("\t\t\tbuildRules = (")
add("\t\t\t);")
add("\t\t\tdependencies = (")
add("\t\t\t);")
add("\t\t\tname = WordPocket;")
add("\t\t\tproductName = WordPocket;")
add("\t\t\tproductReference = %s /* WordPocket.app */;" % APP_PRODUCT_REF)
add("\t\t\tproductType = \"com.apple.product-type.application\";")
add("\t\t};")

add("\t\t%s /* WordPocketTests */ = {" % TEST_TARGET)
add("\t\t\tisa = PBXNativeTarget;")
add("\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXNativeTarget \"WordPocketTests\" */;" % TEST_CONF_LIST)
add("\t\t\tbuildPhases = (")
add("\t\t\t\t%s /* Sources */," % TEST_SOURCES_PHASE)
add("\t\t\t\t%s /* Frameworks */," % TEST_FRAMEWORKS_PHASE)
add("\t\t\t\t%s /* Resources */," % TEST_RESOURCES_PHASE)
add("\t\t\t);")
add("\t\t\tbuildRules = (")
add("\t\t\t);")
add("\t\t\tdependencies = (")
add("\t\t\t\t%s /* PBXTargetDependency */," % TARGET_DEP)
add("\t\t\t);")
add("\t\t\tname = WordPocketTests;")
add("\t\t\tproductName = WordPocketTests;")
add("\t\t\tproductReference = %s /* WordPocketTests.xctest */;" % TEST_PRODUCT_REF)
add("\t\t\tproductType = \"com.apple.product-type.bundle.unit-test\";")
add("\t\t};")
add("/* End PBXNativeTarget section */")
add("")

# --- PBXProject
add("/* Begin PBXProject section */")
add("\t\t%s /* Project object */ = {" % PROJECT_OBJ)
add("\t\t\tisa = PBXProject;")
add("\t\t\tattributes = {")
add("\t\t\t\tLastUpgradeCheck = 0830;")
add("\t\t\t\tORGANIZATIONNAME = \"Mobile Platform Course\";")
add("\t\t\t\tTargetAttributes = {")
add("\t\t\t\t\t%s = {" % APP_TARGET)
add("\t\t\t\t\t\tCreatedOnToolsVersion = 8.3.1;")
add("\t\t\t\t\t\tProvisioningStyle = Automatic;")
add("\t\t\t\t\t};")
add("\t\t\t\t\t%s = {" % TEST_TARGET)
add("\t\t\t\t\t\tCreatedOnToolsVersion = 8.3.1;")
add("\t\t\t\t\t\tProvisioningStyle = Automatic;")
add("\t\t\t\t\t\tTestTargetID = %s;" % APP_TARGET)
add("\t\t\t\t\t};")
add("\t\t\t\t};")
add("\t\t\t};")
add("\t\t\tbuildConfigurationList = %s /* Build configuration list for PBXProject \"WordPocket\" */;" % PROJ_CONF_LIST)
add("\t\t\tcompatibilityVersion = \"Xcode 8.0\";")
add("\t\t\tdevelopmentRegion = zh_CN;")
add("\t\t\thasScannedForEncodings = 0;")
add("\t\t\tknownRegions = (")
add("\t\t\t\tzh_CN,")
add("\t\t\t\tBase,")
add("\t\t\t\ten,")
add("\t\t\t);")
add("\t\t\tmainGroup = %s;" % MAIN_GROUP)
add("\t\t\tproductRefGroup = %s /* Products */;" % PRODUCTS_GROUP)
add("\t\t\tprojectDirPath = \"\";")
add("\t\t\tprojectRoot = \"\";")
add("\t\t\ttargets = (")
add("\t\t\t\t%s /* WordPocket */," % APP_TARGET)
add("\t\t\t\t%s /* WordPocketTests */," % TEST_TARGET)
add("\t\t\t);")
add("\t\t};")
add("/* End PBXProject section */")
add("")

# --- PBXResourcesBuildPhase
add("/* Begin PBXResourcesBuildPhase section */")
add("\t\t%s /* Resources */ = {" % RESOURCES_PHASE)
add("\t\t\tisa = PBXResourcesBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
add("\t\t\t\t%s /* LaunchScreen.storyboard in Resources */," % STORY_BUILD)
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("\t\t%s /* Resources */ = {" % TEST_RESOURCES_PHASE)
add("\t\t\tisa = PBXResourcesBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("/* End PBXResourcesBuildPhase section */")
add("")

# --- PBXSourcesBuildPhase
add("/* Begin PBXSourcesBuildPhase section */")
add("\t\t%s /* Sources */ = {" % SOURCES_PHASE)
add("\t\t\tisa = PBXSourcesBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
for bfid, fref, name in BUILD_FILES:
    add("\t\t\t\t%s /* %s in Sources */," % (bfid, name))
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("\t\t%s /* Sources */ = {" % TEST_SOURCES_PHASE)
add("\t\t\tisa = PBXSourcesBuildPhase;")
add("\t\t\tbuildActionMask = 2147483647;")
add("\t\t\tfiles = (")
for bfid, fref, name in TEST_BUILD_FILES:
    add("\t\t\t\t%s /* %s in Sources */," % (bfid, name))
add("\t\t\t);")
add("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
add("\t\t};")
add("/* End PBXSourcesBuildPhase section */")
add("")

# --- PBXTargetDependency + PBXContainerItemProxy
add("/* Begin PBXContainerItemProxy section */")
add("\t\t%s /* PBXContainerItemProxy */ = {" % CONTAINER_PROXY)
add("\t\t\tisa = PBXContainerItemProxy;")
add("\t\t\tcontainerPortal = %s /* Project object */;" % PROJECT_OBJ)
add("\t\t\tproxyType = 1;")
add("\t\t\tremoteGlobalIDString = %s;" % APP_TARGET)
add("\t\t\tremoteInfo = WordPocket;")
add("\t\t};")
add("/* End PBXContainerItemProxy section */")
add("")
add("/* Begin PBXTargetDependency section */")
add("\t\t%s /* PBXTargetDependency */ = {" % TARGET_DEP)
add("\t\t\tisa = PBXTargetDependency;")
add("\t\t\ttarget = %s /* WordPocket */;" % APP_TARGET)
add("\t\t\ttargetProxy = %s /* PBXContainerItemProxy */;" % CONTAINER_PROXY)
add("\t\t};")
add("/* End PBXTargetDependency section */")
add("")

# --- PBXVariantGroup
add("/* Begin PBXVariantGroup section */")
add("\t\t%s /* LaunchScreen.storyboard */ = {" % STORY_VGROUP)
add("\t\t\tisa = PBXVariantGroup;")
add("\t\t\tchildren = (")
add("\t\t\t\t%s /* Base */," % STORY_BASE)
add("\t\t\t);")
add("\t\t\tname = LaunchScreen.storyboard;")
add("\t\t\tsourceTree = \"<group>\";")
add("\t\t};")
add("/* End PBXVariantGroup section */")
add("")

# --- XCBuildConfiguration
add("/* Begin XCBuildConfiguration section */")

add("\t\t%s /* Debug */ = {" % PROJ_DEBUG)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;")
add("\t\t\t\tCLANG_ANALYZER_NONNULL = YES;")
add("\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = \"gnu++0x\";")
add("\t\t\t\tCLANG_CXX_LIBRARY = \"libc++\";")
add("\t\t\t\tCLANG_ENABLE_MODULES = YES;")
add("\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;")
add("\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;")
add("\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;")
add("\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;")
add("\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;")
add("\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;")
add("\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;")
add("\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;")
add("\t\t\t\tCLANG_WARN__DUPLICATE_METHOD_MATCH = YES;")
add("\t\t\t\t\"CODE_SIGN_IDENTITY[sdk=iphoneos*]\" = \"iPhone Developer\";")
add("\t\t\t\tCOPY_PHASE_STRIP = NO;")
add("\t\t\t\tDEBUG_INFORMATION_FORMAT = dwarf;")
add("\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;")
add("\t\t\t\tENABLE_TESTABILITY = YES;")
add("\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu99;")
add("\t\t\t\tGCC_DYNAMIC_NO_PIC = NO;")
add("\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;")
add("\t\t\t\tGCC_OPTIMIZATION_LEVEL = 0;")
add("\t\t\t\tGCC_PREPROCESSOR_DEFINITIONS = (")
add("\t\t\t\t\t\"DEBUG=1\",")
add("\t\t\t\t\t\"$(inherited)\",")
add("\t\t\t\t);")
add("\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;")
add("\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;")
add("\t\t\t\tGCC_WARN_UNDECLARED_SELECTOR = YES;")
add("\t\t\t\tGCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;")
add("\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;")
add("\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;")
add("\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 10.0;")
add("\t\t\t\tMTL_ENABLE_DEBUG_INFO = YES;")
add("\t\t\t\tONLY_ACTIVE_ARCH = YES;")
add("\t\t\t\tSDKROOT = iphoneos;")
add("\t\t\t\tSWIFT_ACTIVE_COMPILATION_CONDITIONS = DEBUG;")
add("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Onone\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";")
add("\t\t\t};")
add("\t\t\tname = Debug;")
add("\t\t};")

add("\t\t%s /* Release */ = {" % PROJ_RELEASE)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tALWAYS_SEARCH_USER_PATHS = NO;")
add("\t\t\t\tCLANG_ANALYZER_NONNULL = YES;")
add("\t\t\t\tCLANG_CXX_LANGUAGE_STANDARD = \"gnu++0x\";")
add("\t\t\t\tCLANG_CXX_LIBRARY = \"libc++\";")
add("\t\t\t\tCLANG_ENABLE_MODULES = YES;")
add("\t\t\t\tCLANG_ENABLE_OBJC_ARC = YES;")
add("\t\t\t\tCLANG_WARN_BOOL_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_CONSTANT_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_DIRECT_OBJC_ISA_USAGE = YES_ERROR;")
add("\t\t\t\tCLANG_WARN_DOCUMENTATION_COMMENTS = YES;")
add("\t\t\t\tCLANG_WARN_EMPTY_BODY = YES;")
add("\t\t\t\tCLANG_WARN_ENUM_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_INFINITE_RECURSION = YES;")
add("\t\t\t\tCLANG_WARN_INT_CONVERSION = YES;")
add("\t\t\t\tCLANG_WARN_OBJC_ROOT_CLASS = YES_ERROR;")
add("\t\t\t\tCLANG_WARN_SUSPICIOUS_MOVE = YES;")
add("\t\t\t\tCLANG_WARN_UNREACHABLE_CODE = YES;")
add("\t\t\t\tCLANG_WARN__DUPLICATE_METHOD_MATCH = YES;")
add("\t\t\t\t\"CODE_SIGN_IDENTITY[sdk=iphoneos*]\" = \"iPhone Developer\";")
add("\t\t\t\tCOPY_PHASE_STRIP = NO;")
add("\t\t\t\tDEBUG_INFORMATION_FORMAT = \"dwarf-with-dsym\";")
add("\t\t\t\tENABLE_NS_ASSERTIONS = NO;")
add("\t\t\t\tENABLE_STRICT_OBJC_MSGSEND = YES;")
add("\t\t\t\tGCC_C_LANGUAGE_STANDARD = gnu99;")
add("\t\t\t\tGCC_NO_COMMON_BLOCKS = YES;")
add("\t\t\t\tGCC_WARN_64_TO_32_BIT_CONVERSION = YES;")
add("\t\t\t\tGCC_WARN_ABOUT_RETURN_TYPE = YES_ERROR;")
add("\t\t\t\tGCC_WARN_UNDECLARED_SELECTOR = YES;")
add("\t\t\t\tGCC_WARN_UNINITIALIZED_AUTOS = YES_AGGRESSIVE;")
add("\t\t\t\tGCC_WARN_UNUSED_FUNCTION = YES;")
add("\t\t\t\tGCC_WARN_UNUSED_VARIABLE = YES;")
add("\t\t\t\tIPHONEOS_DEPLOYMENT_TARGET = 10.0;")
add("\t\t\t\tMTL_ENABLE_DEBUG_INFO = NO;")
add("\t\t\t\tSDKROOT = iphoneos;")
add("\t\t\t\tSWIFT_OPTIMIZATION_LEVEL = \"-Owholemodule\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tTARGETED_DEVICE_FAMILY = \"1,2\";")
add("\t\t\t\tVALIDATE_PRODUCT = YES;")
add("\t\t\t};")
add("\t\t\tname = Release;")
add("\t\t};")

# App target 配置
add("\t\t%s /* Debug */ = {" % APP_DEBUG)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;")
add("\t\t\t\tCODE_SIGN_IDENTITY = \"iPhone Developer\";")
add("\t\t\t\t\"CODE_SIGN_IDENTITY[sdk=iphonesimulator*]\" = \"\";")
add("\t\t\t\tCURRENT_PROJECT_VERSION = 1;")
add("\t\t\t\tINFOPLIST_FILE = WordPocket/Info.plist;")
add("\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (")
add("\t\t\t\t\t\"$(inherited)\",")
add("\t\t\t\t\t\"@executable_path/Frameworks\",")
add("\t\t\t\t);")
add("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.course.wordpocket;")
add("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tVERSIONING_SYSTEM = \"apple-generic\";")
add("\t\t\t};")
add("\t\t\tname = Debug;")
add("\t\t};")
add("\t\t%s /* Release */ = {" % APP_RELEASE)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;")
add("\t\t\t\tCODE_SIGN_IDENTITY = \"iPhone Developer\";")
add("\t\t\t\t\"CODE_SIGN_IDENTITY[sdk=iphonesimulator*]\" = \"\";")
add("\t\t\t\tCURRENT_PROJECT_VERSION = 1;")
add("\t\t\t\tINFOPLIST_FILE = WordPocket/Info.plist;")
add("\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (")
add("\t\t\t\t\t\"$(inherited)\",")
add("\t\t\t\t\t\"@executable_path/Frameworks\",")
add("\t\t\t\t);")
add("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.course.wordpocket;")
add("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tVERSIONING_SYSTEM = \"apple-generic\";")
add("\t\t\t};")
add("\t\t\tname = Release;")
add("\t\t};")

# 测试 target 配置
add("\t\t%s /* Debug */ = {" % TEST_DEBUG)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tBUNDLE_LOADER = \"$(TEST_HOST)\";")
add("\t\t\t\tINFOPLIST_FILE = WordPocketTests/Info.plist;")
add("\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (")
add("\t\t\t\t\t\"$(inherited)\",")
add("\t\t\t\t\t\"@executable_path/Frameworks\",")
add("\t\t\t\t\t\"@loader_path/Frameworks\",")
add("\t\t\t\t);")
add("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.course.wordpocket.tests;")
add("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tTEST_HOST = \"$(BUILT_PRODUCTS_DIR)/WordPocket.app/WordPocket\";")
add("\t\t\t};")
add("\t\t\tname = Debug;")
add("\t\t};")
add("\t\t%s /* Release */ = {" % TEST_RELEASE)
add("\t\t\tisa = XCBuildConfiguration;")
add("\t\t\tbuildSettings = {")
add("\t\t\t\tBUNDLE_LOADER = \"$(TEST_HOST)\";")
add("\t\t\t\tINFOPLIST_FILE = WordPocketTests/Info.plist;")
add("\t\t\t\tLD_RUNPATH_SEARCH_PATHS = (")
add("\t\t\t\t\t\"$(inherited)\",")
add("\t\t\t\t\t\"@executable_path/Frameworks\",")
add("\t\t\t\t\t\"@loader_path/Frameworks\",")
add("\t\t\t\t);")
add("\t\t\t\tPRODUCT_BUNDLE_IDENTIFIER = com.course.wordpocket.tests;")
add("\t\t\t\tPRODUCT_NAME = \"$(TARGET_NAME)\";")
add("\t\t\t\tSWIFT_VERSION = 3.0;")
add("\t\t\t\tTEST_HOST = \"$(BUILT_PRODUCTS_DIR)/WordPocket.app/WordPocket\";")
add("\t\t\t};")
add("\t\t\tname = Release;")
add("\t\t};")
add("/* End XCBuildConfiguration section */")
add("")

# --- XCConfigurationList
add("/* Begin XCConfigurationList section */")
add("\t\t%s /* Build configuration list for PBXProject \"WordPocket\" */ = {" % PROJ_CONF_LIST)
add("\t\t\tisa = XCConfigurationList;")
add("\t\t\tbuildConfigurations = (")
add("\t\t\t\t%s /* Debug */," % PROJ_DEBUG)
add("\t\t\t\t%s /* Release */," % PROJ_RELEASE)
add("\t\t\t);")
add("\t\t\tdefaultConfigurationIsVisible = 0;")
add("\t\t\tdefaultConfigurationName = Release;")
add("\t\t};")
add("\t\t%s /* Build configuration list for PBXNativeTarget \"WordPocket\" */ = {" % APP_CONF_LIST)
add("\t\t\tisa = XCConfigurationList;")
add("\t\t\tbuildConfigurations = (")
add("\t\t\t\t%s /* Debug */," % APP_DEBUG)
add("\t\t\t\t%s /* Release */," % APP_RELEASE)
add("\t\t\t);")
add("\t\t\tdefaultConfigurationIsVisible = 0;")
add("\t\t\tdefaultConfigurationName = Release;")
add("\t\t};")
add("\t\t%s /* Build configuration list for PBXNativeTarget \"WordPocketTests\" */ = {" % TEST_CONF_LIST)
add("\t\t\tisa = XCConfigurationList;")
add("\t\t\tbuildConfigurations = (")
add("\t\t\t\t%s /* Debug */," % TEST_DEBUG)
add("\t\t\t\t%s /* Release */," % TEST_RELEASE)
add("\t\t\t);")
add("\t\t\tdefaultConfigurationIsVisible = 0;")
add("\t\t\tdefaultConfigurationName = Release;")
add("\t\t};")
add("/* End XCConfigurationList section */")

add("\t};")
add("\trootObject = %s /* Project object */;" % PROJECT_OBJ)
add("}")
add("")

if not os.path.isdir(PROJ):
    os.makedirs(PROJ)

out_path = os.path.join(PROJ, "project.pbxproj")
with io.open(out_path, "w", encoding="utf-8", newline="\n") as f:
    f.write("\n".join(L))

print("WROTE", out_path, len(L), "lines")
print("source files:", len(BUILD_FILES), "test files:", len(TEST_BUILD_FILES))
