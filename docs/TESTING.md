# GRIDLINE — Testing Strategy

## Widget Testing Approach

### In Android Studio
1. **Widget Previews**: Use `@Preview` annotations on Glance composables
   - Preview each widget at all supported sizes
   - Preview light/dark modes
   - Preview with various data states (loaded, loading, error)

2. **Live Widget Testing**:
   - Deploy debug APK to emulator or physical device
   - Add each widget type to home screen
   - Test resizing behavior
   - Verify data updates via WorkManager

3. **Widget Customization Testing**:
   - Modify settings in Widget Studio
   - Verify changes persist across app restarts
   - Verify changes reflect on actual home screen widgets

### Unit Tests
- Repository layer: mock API and Room, verify data flow
- ViewModel tests: verify state management and business logic
- Data mapping: verify DTO → Domain model conversion
- Countdown calculation: verify time-based logic

### Integration Tests
- API → Repository → Room: full data pipeline
- Widget state persistence: DataStore read/write
- WorkManager: verify scheduled updates

### Manual Testing Checklist
- [ ] App launches without crashes
- [ ] All screens navigate correctly
- [ ] Data loads from API and displays
- [ ] Pull-to-refresh works
- [ ] Offline mode shows cached data
- [ ] Error states display correctly
- [ ] Favorite driver/team selection persists
- [ ] Widgets display on home screen
- [ ] Widget data updates periodically
- [ ] Widget customization applies correctly
- [ ] Countdown timer is reasonable (not real-time)
- [ ] Timezone conversion is correct
- [ ] Season transition (offseason) handled gracefully

## API Testing
- Use Jolpica API directly via browser/curl to verify responses
- Test with different seasons (current, historical)
- Test rate limiting behavior
- Verify all endpoints return expected data

## Cost-Related External Services
| Service | Cost | Used For |
|---------|------|----------|
| Jolpica F1 API | FREE | All F1 data |
| OpenF1 | FREE | Optional session data (future) |
| Google Play Billing | No cost to implement | Future subscriptions |

**No paid services are required for the MVP.**
