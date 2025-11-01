# Supabase Integration Guide

## Quick Start

1. **Add Supabase Package to Xcode:**
   - Open Xcode
   - File → Add Package Dependencies...
   - URL: `https://github.com/supabase/supabase-swift`
   - Version: Latest
   - Add product: `Supabase`

2. **Configure Supabase Credentials:**
   - Open `listify/Utilities/Constants.swift`
   - Replace `YOUR_SUPABASE_URL` with your Supabase project URL
   - Replace `YOUR_SUPABASE_ANON_KEY` with your anon key
   - Get these from: Supabase Dashboard → Settings → API

3. **Set Up Database:**
   - Open Supabase Dashboard → SQL Editor
   - Run the SQL from `SUPABASE_SETUP.md`
   - This creates all tables, relationships, and security policies

4. **Update Services to Use Supabase:**
   The code includes both mock and Supabase implementations. Once Supabase is configured, you can update `AuthService.swift` and `ListService.swift` to call the Supabase methods instead of the mock ones.

## Migration Strategy

The app currently uses mock services. To migrate:

### Option 1: Gradual Migration (Recommended)
Keep both implementations and add a feature flag. In `AuthService.swift` and `ListService.swift`, check `Constants.useSupabase` and call the appropriate method.

### Option 2: Full Migration
Replace all mock methods with Supabase methods directly in the main service files.

## Example: Updating AuthService

In `AuthService.swift`, update the `signUp` method:

```swift
func signUp(email: String, password: String, displayName: String) async throws -> User {
    if Constants.useSupabase {
        return try await signUpWithSupabase(email: email, password: password, displayName: displayName)
    } else {
        // Existing mock implementation
        // ...
    }
}
```

Do the same for other authentication methods.

## Testing

1. Start with mock services (current implementation)
2. Configure Supabase
3. Test authentication first
4. Then test list operations
5. Finally test sharing/collaboration

## Troubleshooting

- **Package won't add:** Make sure you're using Xcode 14+ and iOS 15+
- **Connection errors:** Verify your Supabase URL and key are correct
- **RLS errors:** Make sure you've run the SQL setup and the user is authenticated
- **Type errors:** The Supabase Swift SDK uses Codable, ensure your models match the database schema

