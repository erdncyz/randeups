# Implementation Plan

- [x] 1. Implement auto-accept logic in AppointmentService
  - Modify the `createAppointment()` method to check receiver's auto-accept setting after creating the appointment document
  - Fetch the receiver's user profile to get the `autoAcceptAppointments` setting
  - If auto-accept is enabled, immediately update the appointment status to "accepted" and set the `acceptedAt` timestamp
  - Ensure all validation rules (time conflicts, availability) are checked before auto-accepting
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 4.1, 4.2, 4.3, 4.4, 4.5_

- [x] 2. Update notification logic for auto-accepted appointments
  - Modify notification sending in `createAppointment()` to send different notifications based on whether appointment was auto-accepted or requires manual approval
  - When auto-accepted, send acceptance notification to sender using existing `createAppointmentAcceptedNotification()`
  - When auto-accepted, send new appointment notification to receiver informing them of the auto-accepted appointment
  - When pending (auto-accept disabled), use existing `createAppointmentRequestNotification()` for receiver
  - _Requirements: 3.1, 3.2, 3.3, 3.4_

- [x] 3. Add conflict validation for auto-accepted appointments
  - Implement time conflict check before auto-accepting appointments
  - Query existing accepted appointments for the receiver within 30-minute window
  - If conflict detected, prevent auto-accept and notify sender with conflict details
  - Reuse existing conflict detection logic from `acceptAppointment()` method
  - _Requirements: 4.1, 4.2_

- [x] 4. Implement error handling and fallback behavior
  - Add try-catch blocks around auto-accept logic to handle failures gracefully
  - If auto-accept fails, fall back to "pending" status instead of blocking appointment creation
  - Log errors for debugging purposes
  - Ensure appointment creation succeeds even if auto-accept process encounters errors
  - _Requirements: 2.3, 2.4_

- [x] 5. Verify auto-accept setting persistence
  - Confirm that the `autoAcceptAppointments` setting in `AppointmentSettingsScreen` correctly saves to Firebase
  - Verify the setting is properly loaded when the settings screen is opened
  - Test that the setting persists across user sessions
  - _Requirements: 1.1, 1.2, 1.3, 1.4_

- [x] 6. Implement auto-rejection of pending appointments when daily limit reached
  - Create helper method `_autoRejectPendingAppointmentsIfLimitReached()` in AppointmentService
  - After accepting an appointment (in both `acceptAppointment()` and auto-accept logic), check if daily limit is reached
  - Query all pending appointments for the receiver on the same day as the accepted appointment
  - Batch update all pending appointments to "rejected" status with appropriate rejection reason
  - Send rejection notifications to all affected senders explaining the daily limit was reached
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5_

- [ ]* 7. Write integration tests for auto-accept feature
  - Test appointment creation with auto-accept enabled results in "accepted" status
  - Test appointment creation with auto-accept disabled results in "pending" status
  - Test that `acceptedAt` timestamp is set for auto-accepted appointments
  - Test notification flow for both auto-accepted and pending appointments
  - Test conflict detection prevents auto-accept when time conflicts exist
  - Test that pending appointments are auto-rejected when daily limit is reached
  - _Requirements: 2.1, 2.2, 2.3, 3.1, 3.2, 3.3, 4.1, 5.1, 5.2, 5.3_
