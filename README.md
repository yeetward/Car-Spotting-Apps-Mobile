# Mobile Application Development Project for COMP3130

**Application Summary**
Car Spotter is a mobile application designed for users to document and share unique automotive sightings they encounter in daily life. The app allows users to capture photos of interesting vehicles, select the make and model, and tag the location. Car Spotter is more than just a photo-sharing tool — it builds a passionate community where enthusiasts can discover rare cars, connect with fellow fans, and build a personal digital collection. Unlike traditional social media platforms, where car-related content is often lost in cluttered feeds, Car Spotter provides a dedicated space for automobile spotting. From beginners to experts, every car enthusiast can benefit from the intuitive and exciting platform the app offers.

**User Categories**
- Car enthusiasts who love automobiles seek to record and broadcast their discovered vehicles.  
- Automotive photographers wish to exhibit their work while looking for rare vehicles.  
- Collectors and historians focus on recording trendy or hard-to-find automobiles.  
- Individuals who enjoy noticing special vehicles during normal activities want to present their discoveries to others.  
- Automotive journalists use the application to easily note down vehicles they come across.  
- Car dealerships and sellers want to display their vehicles for sale and attract potential buyers.


**Main Functionality**
- Capture and upload car photos
- Add vehicle title and description
- Tag the current location
- Build and manage a personal collection of spotted cars

# Mobile Application Development Project for COMP3130

## Application Summary
Car Spotter is a mobile application designed for users to document and share unique automotive sightings they encounter in daily life. The app allows users to capture photos of interesting vehicles, select the make and model, and tag the location. Car Spotter is more than just a photo-sharing tool — it builds a passionate community where enthusiasts can discover rare cars, connect with fellow fans, and build a personal digital collection.

Unlike traditional social media platforms, where car-related content is often lost in cluttered feeds, Car Spotter provides a dedicated space for automobile spotting. From beginners to experts, every car enthusiast can benefit from the intuitive and exciting platform the app offers.

## Target Audience
Automotive enthusiasts of all experience levels — from casual spotters to dedicated car lovers — who are interested in discovering, documenting, and sharing rare or interesting vehicles.

## Main Functionality
- Capture and upload car photos  
- Add vehicle title and description  
- Tag the current location  
- Build and manage a personal collection of spotted cars  

## Design Differences

### Login and Sign-Up Pages:
- Instead of a button toggle, switching between login and sign-up is done via tappable text.

### Home Page:
- Redesigned container layout to appear as cards, replacing the previously monotonous list style.  
- Added a logout button on the AppBar for quick access (only visible on the Home screen).  
- Maintains a consistent color scheme for the AppBar and bottom navigation bar.

### Upload Page:
- Significantly redesigned:  
  - Extended upload button for better usability.  
  - Added a "Put Location" feature using GPS to tag the user's current location.  
  - Display of uploaded images along with titles and descriptions.  
  - Users can delete uploaded files if desired.  
  - Profile picture is prominently displayed.  
  - The edit profile feature now opens inline, allowing direct editing without redirecting to another screen.  
  - Introduced a vertical triangle-shaped shadowed design for aesthetic improvement.

### Description Page:
- Slightly modified from the original design.  
- Added additional metadata: Title, Views, and Location.

## Deployment Testing
The application was tested on the following platforms:

- ✅ **Android Emulator**  
  (Pixel emulator with Android API level 35 - Android 14)  
  Highly recommended: Stable, supports Firebase features, and mimics real device behavior.

- ⚠️ **Chrome Web Browser**  
  Not recommended:  
  - Limited support for file operations  
  - Image uploads and downloads from Firebase Storage fail due to unsupported File objects and CORS issues

## Known Limitations
- ❌ **iOS not tested:** Due to macOS dependency, iOS behavior may differ or fail on some features.  
- 🌐 **Web platform issues:**  
  - Firebase Storage images fail to upload/load  
  - Image.file is unsupported on Flutter Web  
- 🚫 **Content moderation not implemented:**  
  Users may upload inappropriate content  
- ⏳ **Some features planned but not implemented yet** (e.g., filtering, search, and advanced profile settings)






