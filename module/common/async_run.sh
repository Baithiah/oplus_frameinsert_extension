#!/system/bin/sh
J="$1"; T="$2"; D="$3"; shift 3
OUT="$D/.job_$J.out"; RC="$D/.job_$J.rc"; JS="$D/webroot/job_$J.js"
rm -f "$OUT" "$RC" "$JS"
case "$T" in
  action)    CMD="sh $D/action.sh $D" ;;
  add)       CMD="sh $D/common/pkg_edit.sh add $1 $2" ;;
  del)       CMD="sh $D/common/pkg_edit.sh del $1 $2" ;;
  applyadd)  CMD="sh $D/common/pkg_edit.sh add $1 $2 && sh $D/action.sh $D" ;;
  applydel)  CMD="sh $D/common/pkg_edit.sh del $1 $2 && sh $D/action.sh $D" ;;
  batch)     CMD="sh $D/common/batch_apply.sh $D $*" ;;
  restore)   CMD="sh $D/common/restore.sh $D" ;;
  undo)      CMD="rm -f $D/disable" ;;
  *) echo bad; exit 1 ;;
esac
nohup sh -c "$CMD > \"$OUT\" 2>&1; R=\$?; echo \$R > \"$RC\"; echo window.__COMB_JOB_RC=\$R\; > \"$JS\"" >/dev/null 2>&1 &
echo started
