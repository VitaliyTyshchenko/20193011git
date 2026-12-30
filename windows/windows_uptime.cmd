
set "xq=*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and EventID=1]]"
for /f "tokens=2" %%A in ('wevtutil qe System /q:"%xq%" /rd:true /c:1 /f:text ^| findstr "Date:"') do echo %%A;%date:~10,4%-%date:~4,2%-%date:~7,2%T%time:~0,8%Z



setlocal enabledelayedexpansion

set "xq=*[System[Provider[@Name='Microsoft-Windows-Power-Troubleshooter'] and EventID=1]]"

for /f "tokens=2-7 delims=-T:. " %%a in (
    'wevtutil qe System /q:"%xq%" /rd:true /c:1 /f:text ^| findstr "Date:"'
) do (

    for /f "tokens=1-6" %%g in (
        'wmic path Win32_LocalTime get Day^,Hour^,Minute^,Month^,Second^,Year ^| findstr [0-9]'
    ) do (

        set /a "wakeshift=(14-(1%%b-100))/12"
        set /a "wakeyear=%%a+4800-wakeshift"
        set /a "wakemonth=(1%%b-100)+12*wakeshift-3"
        set /a "wakedays=(1%%c-100)+(153*wakemonth+2)/5+365*wakeyear+wakeyear/4-wakeyear/100+wakeyear/400"

        set /a "nowshift=(14-%%j)/12"
        set /a "nowyear=%%l+4800-nowshift"
        set /a "nowmonth=%%j+12*nowshift-3"
        set /a "nowdays=%%g+(153*nowmonth+2)/5+365*nowyear+nowyear/4-nowyear/100+nowyear/400"

        set /a "totalseconds=(nowdays-wakedays)*86400 + %%h*3600 + %%i*60 + %%k - ((1%%d-100)*3600 + (1%%e-100)*60 + (1%%f-100))"
        set /a "uphours=totalseconds/3600"
        set /a "upminutes=totalseconds/60-uphours*60"
        set /a "upseconds=totalseconds-totalseconds/60*60"

        echo !uphours! hours !upminutes! minutes !upseconds! seconds
    )
)

pause
