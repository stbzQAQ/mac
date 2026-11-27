import io, os

ROOT = r"C:\Users\User\Documents\deepseek-harness\default-workspace\WordPocket"

test_info = '''<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleDevelopmentRegion</key>
	<string>zh_CN</string>
	<key>CFBundleExecutable</key>
	<string>$(EXECUTABLE_NAME)</string>
	<key>CFBundleIdentifier</key>
	<string>$(PRODUCT_BUNDLE_IDENTIFIER)</string>
	<key>CFBundleInfoDictionaryVersion</key>
	<string>6.0</string>
	<key>CFBundleName</key>
	<string>$(PRODUCT_NAME)</string>
	<key>CFBundlePackageType</key>
	<string>BNDL</string>
	<key>CFBundleShortVersionString</key>
	<string>1.0</string>
	<key>CFBundleVersion</key>
	<string>1</string>
</dict>
</plist>
'''

scheme = '''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "0830" version = "1.3">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "__APP_TARGET__"
               BuildableName = "WordPocket.app"
               BlueprintName = "WordPocket"
               ReferencedContainer = "container:WordPocket.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "NO" buildForProfiling = "NO" buildForArchiving = "NO" buildForAnalyzing = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "__TEST_TARGET__"
               BuildableName = "WordPocketTests.xctest"
               BlueprintName = "WordPocketTests"
               ReferencedContainer = "container:WordPocket.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference skipped = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "__TEST_TARGET__"
               BuildableName = "WordPocketTests.xctest"
               BlueprintName = "WordPocketTests"
               ReferencedContainer = "container:WordPocket.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
      <MacroExpansion>
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "__APP_TARGET__"
            BuildableName = "WordPocket.app"
            BlueprintName = "WordPocket"
            ReferencedContainer = "container:WordPocket.xcodeproj">
         </BuildableReference>
      </MacroExpansion>
      <AdditionalOptions>
      </AdditionalOptions>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "__APP_TARGET__"
            BuildableName = "WordPocket.app"
            BlueprintName = "WordPocket"
            ReferencedContainer = "container:WordPocket.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
      <AdditionalOptions>
      </AdditionalOptions>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "__APP_TARGET__"
            BuildableName = "WordPocket.app"
            BlueprintName = "WordPocket"
            ReferencedContainer = "container:WordPocket.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''

def w(path, text):
    d = os.path.dirname(path)
    if d and not os.path.isdir(d):
        os.makedirs(d)
    with io.open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(text)
    print("WROTE", path)

w(os.path.join(ROOT, "WordPocketTests", "Info.plist"), test_info)

# 从 pbxproj 里读取真实 target ID，写进 scheme
pbx = io.open(os.path.join(ROOT, "WordPocket.xcodeproj", "project.pbxproj"), encoding="utf-8").read()
app_id = None
test_id = None
for line in pbx.splitlines():
    if "isa = PBXNativeTarget;" in line:
        target_id = line.split("/*")[0].strip()
        continue
    if "name = WordPocket;" in line and app_id is None and target_id:
        app_id = target_id
    if "name = WordPocketTests;" in line and test_id is None and target_id:
        test_id = target_id

print("app target:", app_id, "test target:", test_id)

scheme = scheme.replace("__APP_TARGET__", app_id).replace("__TEST_TARGET__", test_id)
w(os.path.join(ROOT, "WordPocket.xcodeproj", "xcshareddata", "xcschemes", "WordPocket.xcscheme"), scheme)
