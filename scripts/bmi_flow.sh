#!/bin/bash
P=${APP_ID:-com.mjd.bmihealthy.bmihealthy.test}; mkdir -p shots
dump(){ adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb shell cat /sdcard/u.xml; }
# tapby <substring> : taps the first node whose text or content-desc contains the substring
tapby(){ dump | python3 -c "
import re,sys
x=sys.stdin.read(); k=sys.argv[1]
for n in re.findall(r'<node [^>]*>',x):
    t=re.search(r'text=\"([^\"]*)\"',n); d=re.search(r'content-desc=\"([^\"]*)\"',n); b=re.search(r'bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"',n)
    c=re.search(r'class=\"([^\"]*)\"',n); s=(t.group(1) if t else '')+'|'+(d.group(1) if d else '')+'|'+(c.group(1) if c else '')
    if k in s and b:
        a=[int(v) for v in b.groups()]; print((a[0]+a[2])//2,(a[1]+a[3])//2); break
" "$1" | { read X Y; if [ -n "$X" ]; then adb shell input tap $X $Y; echo "TAP '$1' at $X,$Y"; else echo "NOT FOUND '$1'"; fi; }; }
tapedit(){ dump | python3 -c "
import re,sys
x=sys.stdin.read(); k=int(sys.argv[1]); c=0
for n in re.findall(r'<node [^>]*>',x):
    cl=re.search(r'class=\"([^\"]*)\"',n); b=re.search(r'bounds=\"\[(\d+),(\d+)\]\[(\d+),(\d+)\]\"',n)
    if cl and 'EditText' in cl.group(1) and b:
        if c==k:
            a=[int(v) for v in b.groups()]; print((a[0]+a[2])//2,(a[1]+a[3])//2); break
        c+=1
" "$1" | { read X Y; if [ -n "$X" ]; then adb shell input tap $X $Y; echo "TAP field $1 at $X,$Y"; else echo "NOT FOUND field $1"; fi; }; }
snap(){ sleep 3; adb shell input keyevent KEYCODE_WAKEUP; adb shell svc power stayon true; echo "CLOCK $(adb shell date +%T | tr -d '\r') FOCUS $(adb shell dumpsys window 2>/dev/null | grep -m1 mCurrentFocus | tr -d '\r' | cut -c1-90)"; adb shell screencap -p /sdcard/s_$1.png; adb pull /sdcard/s_$1.png "shots/flow_$1.png" >/dev/null 2>&1; echo "MD5 $1 $(md5sum shots/flow_$1.png | cut -c1-8) WAKE $(adb shell dumpsys power | grep -m1 mWakefulness= | tr -d '\r')"; echo "STEP $1 pid=$(adb shell pidof $P | tr -d '\r')"; dump | grep -o '\(text\|content-desc\)="[^"]\+"' | tr '\n' ' ' | cut -c1-500; echo; }
adb logcat -c
adb logcat -c
adb shell am force-stop $P
adb shell input keyevent 3; sleep 5
for t in 1 2 3 4; do adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 10; [ -n "$(adb shell pidof $P | tr -d '\r')" ] && break; done
sleep 6; dump >/dev/null; snap 1_calc_light
SZ=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1); W=${SZ%x*}; H=${SZ#*x}
echo "SIZE $SZ"
echo "PKGID $(adb shell pm list packages | grep -i bmihealthy | tr -d '\r' | tr '\n' ' ') LABEL_DUMP $(adb shell dumpsys package $P | grep -m2 -E 'versionName|firstInstallTime' | tr -d '\r' | tr '\n' ' ')"
swp(){ adb shell input swipe $((W/2)) $((H*3/4)) $((W/2)) $((H/5)) 150; }
back(){ adb shell input swipe $((W/2)) $((H/5)) $((W/2)) $((H*3/4)) 100; }
tapby "Calculate"; sleep 1; snap 2_empty_errors
tapedit 0; sleep 1; adb shell input text "170"
tapedit 1; sleep 1; adb shell input text "70"
tapedit 2; sleep 1; adb shell input text "30"; snap 3_filled_keyboard
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; snap 4_result_light
back; back; sleep 1
tapby "Imperial"; sleep 1; snap 5_imperial_cleared
tapby "Metric"; sleep 1
tapedit 0; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "1.5.2"
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; snap 6_bad_height
tapedit 0; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "180"
snap 6b_error_clears
tapedit 1; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "95"
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; snap 7_second_result
tapby "History"; sleep 2; snap 8_history_light
tapby "Switch to dark"; adb shell screencap -p /sdcard/s_9a.png; adb pull /sdcard/s_9a.png shots/flow_9a_reveal_mid.png >/dev/null 2>&1; echo "STEP 9a"; sleep 2; snap 9_history_dark
tapby "Calculator"; sleep 2; snap 10_calc_dark

back; back
tapedit 0; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "150"
tapedit 1; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "40"
tapedit 2; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "12"
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; sleep 2; snap 11_child_result
back; back; sleep 1
tapedit 2; sleep 1; adb shell input keyevent KEYCODE_MOVE_END; for i in 1 2 3 4 5 6; do adb shell input keyevent 67; done; adb shell input text "19"
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; sleep 2; snap 11b_age19
adb shell am force-stop $P; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 15
tapby "History"; sleep 2; snap 12_history_after_relaunch
adb shell wm size 360x760; sleep 4; tapby "Calculator"; sleep 2; snap 13_wide_calc
tapby "Calculate"; sleep 2; snap 13b_wide_errors
adb shell wm size 280x520; sleep 4; snap 14_small_errors
tapedit 0; sleep 1; adb shell input text "170"; adb shell input keyevent 4; sleep 1
tapedit 1; sleep 1; adb shell input text "70"; adb shell input keyevent 4; sleep 1
swp; sleep 1; tapedit 2; sleep 1; adb shell input text "30"; snap 14b_small_keyboard
adb shell input keyevent 4; sleep 1
tapby "Calculate"; sleep 2; snap 14c_small_result
adb shell wm size reset
adb logcat -d > shots/flow_logcat.txt 2>/dev/null
echo "FLOW_FATAL=$(grep -c 'FATAL EXCEPTION' shots/flow_logcat.txt)"
grep -A14 'FATAL EXCEPTION' shots/flow_logcat.txt | head -40 | cut -c1-200 | sed "s/^/FATALLOG: /"
for f in $(ls shots/flow_[0-9]*.png | sort); do echo "B64_BEGIN $f"; base64 -w0 "$f"; echo; echo "B64_END $f"; done
