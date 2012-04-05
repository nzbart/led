$buildFolder = join-path $env:temp Build\Led
$scriptFolder = Split-Path -Path $MyInvocation.MyCommand.Definition -Parent

$ErrorActionPreference = 'Stop'

pushd

#Get latest and ensure folder is clean
if(test-path $buildFolder) {
    cd $buildFolder
    git clean -d -x -f
    git reset --hard
    git pull
}
else {
    md $buildFolder
    cd $buildFolder
    git clone https://bartj@bitbucket.org/bartj/led.git .
}
cd Source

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
$nuget = join-path -Resolve $scriptFolder "..\Source\.nuget\NuGet.exe"
& $nuget pack LedApi\LedApi.csproj -Prop Configuration=Release
if(!$?) {
    throw "Failed to build NuGet package."
}

#If this is a release version (i.e. currently tagged), publish to NuGet
if($isReleaseVersion) {
    #TODO: publish
}

popd