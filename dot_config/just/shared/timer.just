[no-exit-message]
[positional-arguments]
_timed label *command:
    @label="$1"; shift; SECONDS=0; "$@"; status=$?; elapsed=$SECONDS; printf '[time] %-22s %3ds\n' "$label" "$elapsed"; exit "$status"
