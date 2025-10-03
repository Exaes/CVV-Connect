# Admin Role Troubleshooting Guide

## Issue: Admin Portal Not Showing After Firebase Role Update

### Quick Solutions (Try These First):

#### 1. **Use the Manual Refresh Option**
- Open the profile menu (person icon in top-right)
- Look for "Refresh Permissions" option
- Tap it to manually refresh your role status
- Check the message that appears

#### 2. **Restart the App Completely**
- Close the app completely (not just minimize)
- Reopen the app and login again
- Check if Admin Portal appears in profile menu

#### 3. **Check Firebase Console Updates**
Make sure you updated the role correctly:

**Firebase Console → Firestore Database → users collection → [Your User Document]**

Ensure the `role` field shows exactly: `admin` (lowercase, no spaces)

### Debugging Steps:

#### Step 1: Check Console Logs
After using "Refresh Permissions", look for these debug messages:

```
🔍 Checking admin status for user: your.email@example.com (UID: abcd1234...)
📄 User document exists: true
👤 User role in Firestore: admin
🎭 Is admin user: true
```

#### Step 2: Common Issues & Solutions

**Issue: "User document not found"**
- Solution: Your user document might not exist in Firestore
- Go to Firebase Console → Firestore → users collection
- Look for a document with your user's UID

**Issue: "User role in Firestore: student" (or null)**
- Solution: The role wasn't updated correctly
- In Firebase Console, click on your user document
- Change the `role` field value to: `admin`
- Make sure there are no extra spaces or capital letters

**Issue: "No current user - not admin"**
- Solution: You might not be logged in
- Sign out and sign back in

#### Step 3: Verify Your User UID
1. Open profile menu → "Refresh Permissions"
2. Look at the console logs for your UID
3. In Firebase Console → Firestore → users collection
4. Make sure you're editing the document with the SAME UID

### Manual Firebase Update Steps:

1. **Go to Firebase Console**: https://console.firebase.google.com/
2. **Select your project**: CVV-Connect
3. **Navigate to Firestore Database**
4. **Go to the 'users' collection**
5. **Find your user document** (by UID shown in debug logs)
6. **Edit the document**:
   - Find the `role` field
   - Change the value to: `admin` (exactly like this, lowercase)
   - Click **Save**

### Expected Behavior After Fix:

1. **Profile Menu should show**:
   - My Profile
   - Settings  
   - **Admin Portal** ← (This should appear in purple)
   - Refresh Permissions
   - Help & Support
   - About
   - Logout

2. **Debug messages should show**:
   - `👤 User role in Firestore: admin`
   - `🎭 Is admin user: true`
   - Success message: "✅ Admin permissions detected!"

### If Still Not Working:

1. **Double-check the exact field name in Firestore**:
   - Should be `role` (not `Role` or `user_role`)
   - Value should be `admin` (not `Admin` or `administrator`)

2. **Try signing out and back in**:
   - Sometimes Firebase needs to refresh the session

3. **Check network connection**:
   - The app needs internet to check Firestore

### Contact Support If Needed:
If none of these steps work, provide these details:
- The exact debug messages from console
- Screenshot of your Firestore user document
- Your user email address