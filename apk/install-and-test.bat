@echo off
setlocal
set ADB="C:\Users\Dell\AppData\Local\Android\Sdk\platform-tools\adb.exe"
set APK="D:\Desktop\sample-test\apk\Thiruvizha-v1.0-release.apk"
set PKG=com.example.thiruvizha

echo ==========================================
echo  Thiruvizha APK - Install and Test
echo ==========================================
echo.

echo [1/7] Connected devices:
%ADB% devices -l
echo.
echo If the list is empty: enable USB debugging on the phone,
echo connect it by USB, accept the "Allow USB debugging" prompt,
echo then run this file again.
echo.
pause

echo [2/7] Installing APK...
%ADB% install -r %APK%
if errorlevel 1 (
  echo INSTALL FAILED - see message above.
  goto :done
)
echo INSTALL OK

echo.
echo [3/7] Clearing logcat and launching app...
%ADB% logcat -c
%ADB% shell monkey -p %PKG% -c android.intent.category.LAUNCHER 1
timeout /t 4 /nobreak >nul

echo.
echo [4/7] Crash check:
%ADB% logcat -d -v brief | findstr /i "FATAL EXCEPTION AndroidRuntime"
if errorlevel 1 (
  echo NO_CRASH_DETECTED
) else (
  echo CRASH_DETECTED - see log above.
)

echo.
echo [5/7] Foreground activity check:
%ADB% shell dumpsys activity activities | findstr /i "mResumedActivity"

echo.
echo [6/7] Home screen check (UI dump):
%ADB% shell uiautomator dump /sdcard/thiruvizha-ui.xml >nul
%ADB% pull /sdcard/thiruvizha-ui.xml "%~dp0thiruvizha-ui.xml" >nul
findstr /i "Preparation checklist" "%~dp0thiruvizha-ui.xml" >nul
if errorlevel 1 (
  echo HOME_SCREEN_TEXT_NOT_FOUND - inspect thiruvizha-ui.xml
) else (
  echo HOME_SCREEN_OK - checklist screen is present
)
%ADB% exec-out screencap -p > "%~dp0thiruvizha-home.png"
echo Screenshot saved: %~dp0thiruvizha-home.png

echo.
echo [7/7] Persistence test:
echo In the app, create/edit a celebration, add a task, add a guest,
echo change RSVP, and add an expense. Note what you entered.
echo Then come back here and press any key.
pause
%ADB% shell am force-stop %PKG%
%ADB% shell monkey -p %PKG% -c android.intent.category.LAUNCHER 1
timeout /t 4 /nobreak >nul
echo App restarted. Confirm your data is still visible.
echo If it is not, check that you did not tap "Delete" by mistake.

:done
echo.
echo Done.
endlocal
