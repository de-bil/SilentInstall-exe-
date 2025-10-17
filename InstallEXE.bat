@echo off
:: Перезапуск в скрытом режиме через PowerShell
if not "%1"=="hidden" (
    powershell -WindowStyle Hidden -Command "Start-Process 'cmd.exe' -ArgumentList '/c \"%~f0\" hidden' -WindowStyle Hidden"
    exit /b
)

:: Основной код
if not exist "C:\Temp\" mkdir C:\Temp
copy "ПУТЬ ДО EXE" "C:\Temp\" >nul 2>&1

:: Удаляем старое задание
schtasks /delete /tn "НАЗВАНИЕ ВАШЕГО ЗАДАНИЯ" /f >nul 2>&1

:: Рассчитываем время: ТЕКУЩЕЕ_ВРЕМЯ + 5 секунд
for /f "tokens=2 delims==" %%G in ('wmic os get localdatetime /value 2^>nul') do set "datetime=%%G"
set /a "futureTime=1%datetime:~8,2% - 100, minutes=(1%datetime:~10,2% - 100) + 5"
set /a "hours=futureTime + minutes / 60, minutes=minutes %% 60"
set "startTime=%hours%:%minutes%:%datetime:~12,2%"

:: Создаём задание с запуском через 5 секунд
schtasks /create /tn "InstallSynologyChat" /tr "\"C:\Temp\НАЗВАНИЕ ФАЙЛА.exe\" /S" /sc ONCE /sd %date% /st %startTime% /ru "ДОМЕН\ЛОГИН" /rp "ПАРОЛЬ" /f >nul

:: Запускаем задание и ждём завершения
schtasks /run /tn "НАЗВАНИЕ ВАШЕГО ЗАДАНИЯ" >nul
timeout /t 5 >nul

schtasks /delete /tn "НАЗВАНИЕ ВАШЕГО ЗАДАНИЯ" /f >nul 2>&1
