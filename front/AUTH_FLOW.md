# Authentication Flow Documentation

## Expected Behavior

The application follows this authentication flow:

1. **User visits the homepage (`/`)**
   - If authenticated → Redirect to `/dashboard`
   - If not authenticated → Redirect to `/landing-page`

2. **On the landing page (`/landing-page`)**
   - Shows landing page content with marketing information
   - Provides "Sign In" and "Sign Up" buttons
   - User can click these buttons to navigate to respective auth pages

3. **On sign in page (`/signin`)**
   - User enters credentials
   - On successful authentication → Redirect to `/dashboard`

4. **On sign up page (`/signup`)**
   - User enters registration details
   - On successful registration → Redirect to `/dashboard`

## Testing the Flow

To test the landing page as an unauthenticated user:

1. Clear browser storage:
   - Open browser developer tools (F12)
   - Go to Application/Storage tab
   - Clear Local Storage for the site
   - Or use an incognito/private browsing window

2. Visit the homepage - you should now see the landing page

## Important Notes

- If a user has an existing session (auth token in localStorage), they will be redirected to the dashboard automatically
- This is standard behavior - returning users with active sessions should go to their dashboard, not the landing page
- New visitors without a session will see the landing page first
- The AuthGuard component protects routes that require authentication