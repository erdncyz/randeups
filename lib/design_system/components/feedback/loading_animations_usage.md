# Loading Animations Usage Guide

This guide demonstrates how to use the various loading animation components in the design system.

## Components Overview

### 1. Skeleton Screens
Pre-built skeleton screens for common card types with shimmer effects.

### 2. Shimmer Cards
Animated cards with shimmer effects for loading states.

### 3. Fade-In Animations
Smooth fade-in animations for loaded content.

## Usage Examples

### Basic Skeleton Loader

```dart
import 'package:randeups/design_system/components/feedback/loading_indicator.dart';

// Simple skeleton loader
SkeletonLoader(
  width: 200,
  height: 20,
  borderRadius: 8,
)
```

### Skeleton Screens

```dart
import 'package:randeups/design_system/components/feedback/skeleton_screens.dart';

// User card skeleton
UserCardSkeleton()

// Appointment card skeleton
AppointmentCardSkeleton()

// Notification card skeleton
NotificationCardSkeleton()

// Stats card skeleton
StatsCardSkeleton()

// Message preview skeleton
MessagePreviewSkeleton()

// Profile header skeleton
ProfileHeaderSkeleton()

// List of skeleton items
ListItemSkeleton(itemCount: 5)
```

### Shimmer Cards

```dart
import 'package:randeups/design_system/components/feedback/shimmer_card.dart';

// Generic shimmer card
ShimmerCard(
  height: 100,
  padding: EdgeInsets.all(16),
  child: YourSkeletonContent(),
)

// Pre-built shimmer cards
ShimmerUserCard()
ShimmerAppointmentCard()
ShimmerStatsCard()
```

### Fade-In Content

```dart
import 'package:randeups/design_system/components/feedback/fade_in_content.dart';

// Simple fade-in
FadeInContent(
  child: YourWidget(),
)

// With custom duration and delay
FadeInContent(
  duration: Duration(milliseconds: 500),
  delay: Duration(milliseconds: 100),
  child: YourWidget(),
)
```

### Loading with Fade-In

```dart
import 'package:randeups/design_system/components/feedback/fade_in_content.dart';

// Automatically switches between loading and content
LoadingFadeIn(
  isLoading: _isLoading,
  loadingSkeleton: ShimmerUserCard(),
  child: UserCard(user: user),
)
```

### Staggered List Animation

```dart
import 'package:randeups/design_system/components/feedback/fade_in_content.dart';

// List with staggered fade-in animation
StaggeredFadeInList(
  itemCount: items.length,
  itemBuilder: (context, index) {
    return YourListItem(item: items[index]);
  },
  staggerDelay: Duration(milliseconds: 50),
)
```

## Complete Screen Example

```dart
import 'package:flutter/material.dart';
import 'package:randeups/design_system/components/feedback/fade_in_content.dart';
import 'package:randeups/design_system/components/feedback/shimmer_card.dart';
import 'package:randeups/design_system/components/cards/user_card.dart';

class UsersScreen extends StatefulWidget {
  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  bool _isLoading = true;
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    
    // Simulate API call
    await Future.delayed(Duration(seconds: 2));
    
    // Load users...
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Users')),
      body: _isLoading
          ? ListView.builder(
              itemCount: 5,
              itemBuilder: (context, index) => ShimmerUserCard(),
            )
          : StaggeredFadeInList(
              itemCount: _users.length,
              itemBuilder: (context, index) {
                return UserCard(user: _users[index]);
              },
            ),
    );
  }
}
```

## Best Practices

1. **Match Loading State to Content**: Use skeleton screens that match the actual content layout
2. **Consistent Duration**: Use the predefined animation durations from `AppAnimations`
3. **Stagger List Items**: For lists, use staggered animations for a more polished feel
4. **Shimmer for Cards**: Use shimmer cards for card-based layouts
5. **Fade-In for Content**: Always fade in loaded content for smooth transitions

## Performance Tips

1. Use `const` constructors where possible
2. Limit the number of simultaneous animations
3. Use `RepaintBoundary` for complex shimmer effects if needed
4. Consider using skeleton screens for slow network conditions
