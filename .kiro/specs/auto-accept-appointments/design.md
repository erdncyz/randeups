# Design Document

## Overview

This design implements automatic appointment acceptance functionality based on user preferences. The system will check the receiver's `autoAcceptAppointments` setting when creating a new appointment and automatically set the status to "accepted" if enabled, bypassing the manual approval step. The design ensures that all existing validation rules (time conflicts, availability constraints) are still enforced for auto-accepted appointments.

## Architecture

### Current System Flow
1. Sender creates appointment → Status set to "pending"
2. Receiver gets notification about pending appointment
3. Receiver manually accepts/rejects → Status updated
4. Sender gets notification about acceptance/rejection

### New System Flow with Auto-Accept
1. Sender creates appointment
2. System checks receiver's `autoAcceptAppointments` setting
3. **If auto-accept enabled:**
   - Status set to "accepted" immediately
   - `acceptedAt` timestamp set to current time
   - Both sender and receiver get acceptance notifications
4. **If auto-accept disabled:**
   - Status set to "pending" (existing behavior)
   - Receiver gets request notification (existing behavior)

## Components and Interfaces

### 1. AppointmentService Modifications

**File:** `lib/services/appointment_service.dart`

**Method to Modify:** `createAppointment()`

**Changes:**
- After creating the appointment document, fetch the receiver's user profile
- Check the `autoAcceptAppointments` setting from the receiver's profile
- If enabled, immediately update the appointment status to "accepted" and set `acceptedAt` timestamp
- Send appropriate notifications based on whether the appointment was auto-accepted or requires manual approval

**New Helper Method:** `_autoAcceptAppointment(String appointmentId, String receiverId)`
- Validates that auto-accept is enabled for the receiver
- Checks for time conflicts with existing accepted appointments
- Updates appointment status to "accepted"
- Sets `acceptedAt` timestamp
- Returns success/failure status

### 2. Notification Service Modifications

**File:** `lib/services/notification_service.dart`

**New Method:** `createAutoAcceptedAppointmentNotification()`
- Sends notification to sender that appointment was automatically accepted
- Sends notification to receiver about new accepted appointment
- Includes appointment details (title, time, location)

**Existing Methods to Use:**
- `createAppointmentAcceptedNotification()` - Can be reused for sender notification
- Create new notification type for receiver about auto-accepted appointment

### 3. User Model

**File:** `lib/models/user_model.dart`

**No changes needed** - The `autoAcceptAppointments` setting already exists in the `appointmentSettings` map with a default value of `true`.

### 4. Appointment Model

**File:** `lib/models/appointment_model.dart`

**No changes needed** - The model already supports `acceptedAt` timestamp and status management.

## Data Models

### UserModel.appointmentSettings
```dart
{
  'isPrivateProfile': bool,
  'autoAcceptAppointments': bool,  // ← This setting controls auto-accept
  'availableDays': List<int>,
  'availableHours': Map<String, String>,
  'maxAppointmentsPerDay': int,
  'minNoticeHours': int,
  'blockedDates': List<String>,
  'blockedTimeSlots': Map<String, List<String>>
}
```

### AppointmentModel Status Flow
```
Creation → Check autoAcceptAppointments
           ↓                    ↓
      true (auto)          false (manual)
           ↓                    ↓
      "accepted"            "pending"
           ↓                    ↓
   acceptedAt set        awaits manual action
```

## Error Handling

### Validation Before Auto-Accept
Even when auto-accept is enabled, the system must validate:

1. **Time Conflict Check**
   - Query existing accepted appointments for the receiver
   - Check if any appointment is within 30 minutes of the requested time
   - If conflict exists, reject the appointment and notify sender

2. **Availability Constraints**
   - Verify appointment is on an available day
   - Verify appointment is within available hours
   - Verify minimum notice hours requirement
   - Verify max appointments per day not exceeded

3. **Error Scenarios**
   - If validation fails during auto-accept, set status to "rejected" with reason
   - Send notification to sender explaining why appointment was rejected
   - Log error for debugging

### Fallback Behavior
- If auto-accept process fails for any reason, fall back to "pending" status
- Log the error but don't block appointment creation
- Receiver can still manually accept the appointment

## Testing Strategy

### Unit Tests
1. Test `autoAcceptAppointments` setting retrieval from user profile
2. Test appointment status is set to "accepted" when auto-accept is enabled
3. Test appointment status is set to "pending" when auto-accept is disabled
4. Test `acceptedAt` timestamp is set correctly for auto-accepted appointments
5. Test conflict detection works for auto-accepted appointments

### Integration Tests
1. Test end-to-end appointment creation with auto-accept enabled
2. Test end-to-end appointment creation with auto-accept disabled
3. Test notification flow for auto-accepted appointments
4. Test notification flow for pending appointments
5. Test that validation rules are enforced for auto-accepted appointments

### Edge Cases to Test
1. Receiver changes auto-accept setting while appointment is being created
2. Multiple appointments created simultaneously for same receiver with auto-accept
3. Auto-accept enabled but appointment violates availability constraints
4. Auto-accept enabled but time conflict exists
5. Network failure during auto-accept process

## Implementation Notes

### Performance Considerations
- Fetching receiver profile adds one additional Firestore read per appointment creation
- This is acceptable as appointment creation is not a high-frequency operation
- Consider caching receiver profiles if performance becomes an issue

### Backward Compatibility
- Existing appointments are not affected
- Users who haven't set `autoAcceptAppointments` will default to `true` (existing default)
- No database migration needed

### Security Considerations
- Auto-accept setting is stored in user's own document (secure)
- Only the receiver can modify their auto-accept setting
- Sender cannot override receiver's auto-accept preference
- All existing permission checks remain in place

## Auto-Rejection of Pending Appointments When Limit Reached

### Overview
When a user's daily appointment limit is reached, any pending appointments for that day should be automatically rejected. This prevents the receiver from having to manually reject appointments they cannot accept due to their limit.

### Implementation Approach

**Trigger Point:** After any appointment is accepted (either manually or auto-accepted)

**Process:**
1. Check if the daily limit has been reached for that day
2. If limit reached, query all pending appointments for the receiver on that same day
3. For each pending appointment:
   - Update status to "rejected"
   - Set rejection reason to indicate daily limit reached
   - Send notification to sender explaining the rejection

**Method Location:** `AppointmentService.acceptAppointment()` and auto-accept logic

**New Helper Method:** `_autoRejectPendingAppointmentsIfLimitReached(String receiverId, DateTime appointmentDate)`
- Counts accepted appointments for the receiver on the given date
- Compares count to receiver's `maxAppointmentsPerDay` setting
- If limit reached or exceeded, queries pending appointments for that day
- Batch updates all pending appointments to rejected status
- Sends rejection notifications to all affected senders

### Data Flow
```
Appointment Accepted
       ↓
Check Daily Limit
       ↓
Limit Reached? ──No──→ Done
       ↓ Yes
Query Pending Appointments for Same Day
       ↓
Update All to "rejected"
       ↓
Send Rejection Notifications
```

## Design Decisions

### Decision 1: Auto-Accept Happens at Creation Time
**Rationale:** Accepting immediately at creation time provides instant feedback to the sender and simplifies the state machine. Alternative of accepting asynchronously would add complexity.

### Decision 2: Validation Rules Still Apply
**Rationale:** Auto-accept is a convenience feature, not a bypass for business rules. Time conflicts and availability constraints must still be respected to prevent double-booking.

### Decision 3: Fallback to Pending on Error
**Rationale:** If auto-accept fails, falling back to pending ensures appointments aren't lost and receivers can still manually process them.

### Decision 4: Separate Notifications for Auto-Accept
**Rationale:** Users should be clearly informed when an appointment was auto-accepted vs manually accepted, as this affects their expectations and workflow.

### Decision 5: Auto-Reject Pending When Limit Reached
**Rationale:** Automatically rejecting pending appointments when the daily limit is reached reduces manual work for receivers and provides immediate feedback to senders. This prevents pending appointments from sitting in limbo when they cannot be accepted.
