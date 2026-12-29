import 'dart:io';

void main() async {
  stdout.writeln("🔨 Build Script - Auto Version Increment");
  stdout.writeln("=" * 50);

  // Step 1: Check for code changes using git
  final gitStatus = await Process.run("git", [
    "status",
    "--porcelain",
  ], runInShell: true);
  final hasChanges = (gitStatus.stdout as String).isNotEmpty;

  if (hasChanges) {
    stdout.writeln("✓ Code changes detected - incrementing version...");
    await _incrementVersion();
  } else {
    stdout.writeln("✓ No code changes detected - keeping current version");
  }

  // Step 2: Build APK
  stdout.writeln("\n📦 Building APK...");
  var result = await Process.run("flutter", [
    "build",
    "apk",
    "--release",
  ], runInShell: true);

  stdout.write(result.stdout);
  stderr.write(result.stderr);

  // Step 3: Rename APK with version
  final apkPath = "build/app/outputs/flutter-apk/app-release.apk";

  if (!File(apkPath).existsSync()) {
    stdout.writeln("❌ APK not found!");
    return;
  }

  final pubspec = File("pubspec.yaml").readAsStringSync();
  final regex = RegExp(r'version:\s*([^\s]+)');
  final match = regex.firstMatch(pubspec);

  if (match == null) {
    stdout.writeln("❌ Version not found");
    return;
  }

  final version = match.group(1)!.replaceAll("+", "-");
  final newName = "lumbungemasku-$version.apk";
  final newPath = "build/app/outputs/flutter-apk/$newName";

  File(apkPath).renameSync(newPath);

  stdout.writeln("\n✅ APK renamed to: $newName");
  stdout.writeln("=" * 50);
}

Future<void> _incrementVersion() async {
  final pubspecFile = File("pubspec.yaml");
  final pubspec = pubspecFile.readAsStringSync();

  // Parse current version: YYYY.MAJOR.MINOR+BUILD
  final regex = RegExp(r'version:\s*(\d{4})\.(\d+)\.(\d+)\+(\d+)');
  final match = regex.firstMatch(pubspec);

  if (match == null) {
    stdout.writeln("❌ Invalid version format in pubspec.yaml");
    return;
  }

  final year = match.group(1)!;
  final major = match.group(2)!;
  final minor = int.parse(match.group(3)!);
  // Increment minor version + reset build
  final newMinor = minor + 1;
  final newBuild = 1;
  final newVersion = "$year.$major.$newMinor+$newBuild";

  // Update pubspec.yaml
  final updatedPubspec = pubspec.replaceFirst(regex, "version: $newVersion");

  pubspecFile.writeAsStringSync(updatedPubspec);
  stdout.writeln("  Version: ${match.group(0)} → $newVersion");
}
