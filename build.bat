@echo off

mkdir build
pushd build

odin build ..\src -debug -out:microslop.exe -extra-linker-flags:"/LIBPATH:%VULKAN_SDK%\Lib"

set "RESULT=%ERRORLEVEL%"

popd

exit /b %RESULT%
