// firebase.js
import { initializeApp } from "firebase/app";
import { getFirestore } from "firebase/firestore";
import { getAuth } from "firebase/auth";
import { getStorage } from "firebase/storage";

const firebaseConfig = {
  apiKey: "AIzaSyD4ndbkkN1WQV4CmvXQ0mtDMlaceJaPa1A",
  authDomain: "nearbyoff-180c9.firebaseapp.com",
  projectId: "nearbyoff-180c9",
  storageBucket: "nearbyoff-180c9.appspot.com", // ✅ fixed: remove ".firebasestorage.app"
  messagingSenderId: "488305357678",
  appId: "1:488305357678:web:1720d18908766311b0477f",
  measurementId: "G-L1PCL2HD9Q"
};

const app = initializeApp(firebaseConfig);
export const db = getFirestore(app);
export const auth = getAuth(app);
export const storage = getStorage(app);
