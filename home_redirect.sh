#!/system/bin/sh
logcat -b events -v raw -T 1 | while IFS= read -r line; do
  case "$line" in
    *IntroActivity*)
      am start -n com.klevico.monet/.HomeActivity >/dev/null 2>&1
      ;;
  esac
done
