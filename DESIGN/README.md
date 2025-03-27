# Mobile App Design
Title : Car Spotter

Tagline: See, Spot, and Share it

# Overview

Users of Car Spotter, use the mobile application to document and exchange information about unique automotive finds during their regular activities. Users can capture whatever vehicle catches their eye through the app then select its make and model before tagging its position. Car Spotter operates beyond being a photo-sharing network to create an enthusiastic community that lets users both find exclusive vehicles and connect with automotive enthusiasts as well as develop their own personal collections.

Car Spotter distinctively targets automobile spotting in its exclusive platform because users not find vehicle posts in traditional social media crowded feeds. Every car enthusiast from beginner to expert will benefit from the easy method Car Spotter provides to document and discover vehicles within an exciting platform.

# Purpose & Functionality

The primary function of Car Spotter is to enable users to quickly and easily document vehicles they encounter in their daily lives. Whether it's a rare supercar parked on the street, a vintage classic spotted at a car show, or a unique custom build at a local meet, users can take a photo of the vehicle, add relevant details such as the make and model, and tag the location where they found it. This data is then shared with the community, allowing other users to discover and interact with posts of interest.

Beyond its basic function of photo-sharing, Car Spotter fosters a sense of community among car lovers. By creating a space dedicated solely to automotive content, it ensures that users can engage with relevant content without the distractions of a general social media platform. 


# Main Features:
- **Spot and Share**: Users can post car sightings by adding pictures and descriptions linked to their site location.
- **User Profile**: Each user maintains a profile page for monitoring their car sightings as well as allowing profile interaction with their followers.
- **Home Feed**: Users can browse posts made by others in a simple feed format.
- **User Authentication**: Users can log in and log out, ensuring credibility and security.



# future feature might be a consideration
- **Maps**: Through the Interactive Map, all submitted car reports appear on the map, allowing users to locate uncommon vehicles in their area. *(Not sure how to implement it in Flutter)*
- **Community**: The platform promotes community growth by enabling users to like and comment on all car spotting posts that others submit. *(Have a possibility to add it)*
- **Search and Filter**: The application enables users to conduct targeted searches to display automobiles based on make, type, vehicle specifications, and search locations. *(Not sure how to implement it in Flutter)*
- **Leaderboard and Achievement**: A reward system implemented through Leaderboard & Achievements includes badges and rankings to honor frequent car spotting activities. *(Not sure how to implement it in Flutter)*
- **Favorites and Collection**: Users can create preferred sighting lists, which they can arrange into unique collections. *(Have a possibility to add it)*
- **Event Tracker**: Users can discover nearby car shows, races, and additional automotive events using the Event Tracker. *(Not sure how to implement it in Flutter)*
- **Daily Spotting Challenge**: Spotting Challenges appear daily to encourage users to participate by completing spotting tasks. *(Not sure how to implement it in Flutter)*
- **AI-powered Car Recognition**: Automatically identifies vehicles from images. *(Not sure how to implement it in Flutter)*
- **Direct Messaging**: Allows users to discuss their sightings. *(Not sure how to implement it in Flutter)*
- **Advanced Filters**: Enables filtering based on rarity, region, or car type. *(Not sure how to implement it in Flutter)*
- **Gamification Elements**: Includes rewards and challenges to enhance user engagement. *(Not sure how to implement it in Flutter)*
- **Integration with Automotive Databases**: Provides detailed car specifications. *(Not sure how to implement it in Flutter)*
- **Spotting Events and Competitions**: Increases user engagement through events and competitions. *(Not sure how to implement it in Flutter)*


# Target Users:

**Car enthusiasts** who love automobiles seek to record and broadcast their discovered vehicles.
Both automotive **photographers** who wish to exhibit their work while looking for rare vehicles fall into this category.
The **collectors and historians** group maintains focus on recording trendy or hard-to-find automobiles.
Any person who gets pleasure from noticing special vehicles during normal activities wishes to present their discoveries to others makes up this category of users.
**Automotive Journalists** depend on the application because they require a solution to easily note down the vehicles which come across their path.
**Car Dealerships and Sellers** wish to display their vehicles for sale as well as drive traffic from potential buyers.

# User Personas
- **Jake (Car Enthusiast)** - A 25-year-old mechanic who loves finding and sharing JDM cars. He spends his weekends attending car meets and spotting rare imports.
- **Lisa (Photographer)** - A 30-year-old automotive photographer who uses the app to showcase her high-quality images of classic and exotic cars.
- **Mike (Casual User)** - A 40-year-old dad who enjoys pointing out cool cars to his kids and logs them for fun on the app.
- **Emma (Collector)** - A 50-year-old classic car collector who uses the app to keep track of rare models she finds at car shows and auctions.
- **Chris (Social Media Influencer)** - A 22-year-old influencer who shares car spotting content with his audience and engages with the car community.
- **Steve (Automotive Journalist)** - A 35-year-old journalist who uses the app to document cars for articles and social media.


# wireframe
Link: https://www.figma.com/proto/nEyeMmiSzt9EqFOQQoj18f/Untitled?node-id=77-77&t=GmHtkDEjKMRFs2xY-1

![alt text](HomePage.png)

-Home Page: A feed displaying recently spotted cars with images and descriptions, on the below page there are buttons that you can pressed to go to profile page and upload page, and when you press the image you will be directed to the detail care page 

![alt text](UploadPage.png)

-Upload Page: here where you can add your car picture, name, and description of the car you want to add and share

![alt text](ProfilePage.png)

-Profile Page: you can see the detail of the user such as profile picture, name, email, password, phone number, and city. Here you can edit the detail of your profile picture

![alt text](LoginPage.png)

-LoginPage: this page is used to autheticate the credibility of the user by inserting the gmail and password, if you dont have the account you can create the account by clicking the sign up button.

![alt text](SignUp.png)

-Sign up page: if you dont have your account you can register your account here, by adding email and password. The valid email and password are required, there is also a button on top left of the box to go back to the login page

![alt text](EditProfileDetailPage.png)

-Edit profile page: this page is appear when you want to edit the your profile

![alt text](DetailCarPage.png)

-in here you can see the name of the car, picture, and descriptions that are being uploaded by the user.


# MVP Scope

### MVP Features to Implement:

- **User Authentication**: Ensures user credibility by allowing login and verification.
- **User Profile Settings**: Allows users to update details such as email, password, profile picture, country, and phone number.
- **Car Spotting Submission**: Enables users to submit photos, names, and descriptions of spotted cars.
- **Home Feed**: Displays a listing of submitted car sightings for users to browse.





# Technical Considerations
### Tech Stack:

- **Frontend**: Flutter (for cross-platform mobile development on iOS and Android)
- **Backend**: Firebase (for authentication, database, and cloud storage)
- **Database**: Firestore (NoSQL database for storing car sightings and user data)
- **Location Services**: Google Maps API (for interactive mapping)
- **Authentication**: Firebase Authentication (Google and email sign-in options)



# Development Roadmap
Phase 1: Planning & Research (1-2 Weeks)
-finalizes the list of features while defining the most essential functionalities required for the application.
-Research competitors and similar applications.
-Establish design guidelines and wireframes.

Phase 2: MVP Development (4-6 Weeks)
-Set up Firebase authentication and Firestore database.
-Implement user authentication (sign up, login, logout).
-Develop user profile functionality (profile picture, email, password management).
-Implement car spotting submission (photo upload, description, tagging location).
-Develop home feed to display posts from other users.
-Basic UI/UX implementation with Flutter.

Phase 3: Testing & Refinement (2-3 Weeks)
-Identify and fix bugs and performance issues.
-Refine UI/UX for smoother user experience.
-might be adding some possibility features.


# Conclusion:
Car Spotter is a unique and engaging platform designed for car enthusiasts to document and share their automotive discoveries with like-minded individuals. By seamlessly integrating photography, interactive mapping, and social engagement, the app creates a dynamic and immersive experience for users passionate about rare and exotic vehicles.

At its core, Car Spotter provides essential features that make car spotting simple and interactive. Users can easily spot and share unique car sightings by uploading photos, adding descriptions, and linking them to their site location. The user profile feature allows individuals to maintain a collection of their spotted cars while enabling interaction with followers, fostering a community-driven experience. The home feed presents an engaging way to browse and discover car sightings shared by others, making it easy for enthusiasts to explore rare and exotic vehicles from around the world. Additionally, user authentication ensures a secure and credible environment where users can log in, log out, and manage their accounts safely.

While the app currently focuses on these core functionalities, there is significant potential for expansion as it evolves. Future updates could introduce search and filtering capabilities, allowing users to find specific makes and models more efficiently. Additional enhancements, such as commenting features, advanced filtering options, and exclusive car-spotting events, could further enrich the user experience and solidify Car Spotter as the ultimate platform for automotive enthusiasts.

Overall, Car Spotter serves as a digital hub for car enthusiasts, preserving unique automotive moments and creating an interactive platform where users can share their passion for cars. As the application evolves, it has the potential to introduce even more features, such as search and filter, comment , advanced filtering, and exclusive events, making it the go-to app for car lovers worldwide.



