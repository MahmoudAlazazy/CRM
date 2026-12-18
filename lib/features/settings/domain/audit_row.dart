/// One line of the settings audit log: who did what, and when.
typedef AuditRow = ({
  String actor,
  String what,
  String detail,
  String when,
});
