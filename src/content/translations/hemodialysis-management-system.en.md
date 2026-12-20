## Why I built it

A dialysis session is more than a form. Before treatment, staff confirm the shift, station, active prescription, and orders due. During treatment, they record observations and confirm what was actually carried out. Later, the team reviews quality data. When those details live in separate logs, staff have to reconcile them at every handoff. This system links those records around each treatment session.

## Three design decisions

- **Catch scheduling conflicts early.** Shift or station changes are checked for zone compatibility and occupancy.
- **Load context, require human confirmation.** The workspace loads the active prescription and selects orders due for that session according to their frequency. Nursing staff review them and record execution; loading an order does not mark it as completed.
- **Make routine records useful for quality review.** Treatment and execution records support later alerts, routine metrics, and monthly reports that staff can review and trace.

## Technical implementation

The workspace is built with React, TypeScript, and Ant Design. Node.js and Express handle business rules, PostgreSQL links schedules, prescriptions, orders, and treatment records, and Redis supports caching and session-related functions. Access is role-based and key changes are audited.
