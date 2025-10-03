# Admin Role Setup Instructions

## Method 1: Using Firebase Console (Recommended)

### Step 1: Access Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **CVV-Connect**
3. Navigate to **Firestore Database**

### Step 2: Find User to Promote
1. Go to the `users` collection
2. Find the user you want to make an admin
3. Click on their document (identified by their UID)

### Step 3: Update User Role
1. In the user document, find the `role` field
2. Change the value from `student` to `admin`
3. Click **Save**

### Step 4: Test Admin Access
1. Open the app
2. Login with the promoted user's credentials
3. Check the profile menu (person icon in top-right)
4. You should see "Admin Portal" option (purple colored)
5. Tap "Admin Portal" to access the admin dashboard

## Method 2: Using Firebase CLI (Advanced)

### Update User Role via Firestore
```javascript
// Run this in Firebase Console > Firestore > Query
// Replace 'USER_UID' with actual user ID
await db.collection('users').doc('USER_UID').update({
  role: 'admin',
  promotedAt: firebase.firestore.FieldValue.serverTimestamp()
});
```

## Testing the Admin Flow

### 1. Regular User Experience
- Login with non-admin account
- Profile menu should NOT show "Admin Portal" option
- Only shows: My Profile, Settings, Help & Support, About, Logout

### 2. Admin User Experience
- Login with admin account
- Profile menu shows additional "Admin Portal" option (in purple)
- Clicking "Admin Portal" navigates to admin login screen
- Enter same credentials again for security verification
- Access admin dashboard with user statistics and management options

### 3. Admin Portal Features
Once logged into admin portal, you can access:
- **Dashboard**: User statistics and overview
- **User Management**: View/manage all users by role (All, Students, Faculty, Admins)
- **Event Management**: Coming soon placeholder
- **News Management**: Coming soon placeholder

## Available User Roles
- `student`: Default role for new registrations
- `faculty`: For faculty members
- `admin`: Full administrative privileges

## Security Notes
1. Admin portal requires double authentication (app login + admin login)
2. Only users with `role: 'admin'` can access the admin portal
3. Admin role must be set manually via Firebase Console
4. Self-demotion is prevented (admins cannot remove their own admin privileges)

## Troubleshooting

### "Admin Portal" not showing in menu
- Check user's `role` field in Firestore is set to `'admin'`
- Restart the app after role change
- Verify user is logged in

### "Access Denied" error in admin login
- User's role is not set to `admin` in Firestore
- User document doesn't exist in `users` collection
- Network connectivity issues

### Admin dashboard not loading
- Check internet connection
- Verify Firestore security rules allow admin read access
- Check console logs for detailed error messages