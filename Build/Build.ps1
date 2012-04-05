$scriptFolder = Split-Path -Path $MyInvocation.MyCommand.Definition -Parent

$ErrorActionPreference = 'Stop'

pushd (join-path -resolve $scriptFolder ..\Source)

#Read latest version tag
$tag = git describe --match v* --tags
$parts = ($tag).split('-') 
if($parts[0] -notmatch '^v(\d+)\.(\d+)\.(\d+)$') {
    throw "Invalid tag format. Expected MAJOR.MINOR.PATCH format."
}
$major = $Matches[1]
$minor = $Matches[2]
$patch = $Matches[3]
$isReleaseVersion = $parts.length -eq 1
if($isReleaseVersion) {
    $revision = 0
    $semanticVersionSuffix = ''
} else {
    $revision = $parts[1]
    $semanticVersionSuffix = '+build.' + $parts[1]
}

#Set assembly versions
dir -r -i AssemblyInfo.cs | % {
    & "$scriptFolder\SetAssemblyVersions" $_ $major $minor $patch $revision $semanticVersionSuffix
}

#Build
msbuild LedApi.sln /p:Configuration=Release /m
if(!$?) {
    throw "Build failed."
}

#Run tests
mstest /testcontainer:LedApiTests\bin\Release\LedApiTests.dll
if(!$?) {
    throw "Tests failed."
}

#build NuGet package
& ".nuget\NuGet.exe" pack LedApi\LedApi.csproj -Prop Configuration=Release -OutputDirectory LedApi\bin\Release
if(!$?) {
    throw "Failed to build NuGet package."
}

popd