Write-Host "🧹 Nettoyage en cours..."

# 1. Supprimer les dossiers build/ et .dart_tool/ dans le projet actuel
$projectPath = Get-Location
Remove-Item "$projectPath\build" -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item "$projectPath\.dart_tool" -Recurse -Force -ErrorAction SilentlyContinue

# 2. Supprimer les APK générés
$apkPath = "$projectPath\build\app\outputs\flutter-apk"
Remove-Item "$apkPath" -Recurse -Force -ErrorAction SilentlyContinue

# 3. Supprimer le cache global de Gradle
$gradleCache = "$env:USERPROFILE\.gradle"
if (Test-Path $gradleCache) {
    Remove-Item $gradleCache -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "✅ Cache Gradle supprimé"
}

# 4. Supprimer le cache Flutter pub obsolète
$flutterPubCache = "$env:LOCALAPPDATA\Pub\Cache"
if (Test-Path $flutterPubCache) {
    Remove-Item "$flutterPubCache\temp" -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "✅ Cache Flutter Pub temp supprimé"
}

# 5. Supprimer le cache Android
$androidCache = "$env:USERPROFILE\.android\cache"
if (Test-Path $androidCache) {
    Remove-Item $androidCache -Recurse -Force -ErrorAction SilentlyContinue
    Write-Host "✅ Cache Android supprimé"
}

Write-Host "`n✅ Nettoyage terminé !"
