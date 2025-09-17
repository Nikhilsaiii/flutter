import React from "react";
import OfferForm from "../components/OfferForm";
import OfferList from "../components/OfferList";
import ProfileSection from "../components/ProfileSection"; // ✅ make sure this exists
import { auth } from "../firebase";
import { signOut } from "firebase/auth";
import { useNavigate } from "react-router-dom";

function BusinessDashboard() {
  const navigate = useNavigate();

  const handleLogout = async () => {
    await signOut(auth);
    navigate("/");
  };

  return (
    <div className="flex gap-6 p-6 bg-gray-50 min-h-screen">
      {/* ✅ Left Sidebar - Profile */}
      <aside className="w-1/3">
        <ProfileSection />
      </aside>

      {/* ✅ Right Main Content */}
      <main className="w-2/3">
        <div className="bg-white rounded-xl shadow p-6 mb-6">
          <h1 className="text-2xl font-bold mb-2">Business Dashboard</h1>
          <p className="text-gray-600 mb-4">
            Welcome, here you can post your offers 🎉
          </p>
        </div>

        <div className="bg-white rounded-xl shadow p-6 mb-6">
          <OfferForm />
        </div>

        <div className="bg-white rounded-xl shadow p-6 mb-6">
          <OfferList />
        </div>

        <button
          onClick={handleLogout}
          className="mt-4 px-4 py-2 bg-red-500 text-white rounded-lg hover:bg-red-600 transition"
        >
          Logout
        </button>
      </main>
    </div>
  );
}

export default BusinessDashboard;
