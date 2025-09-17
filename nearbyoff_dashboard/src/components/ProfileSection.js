import React from "react";

function ProfileSection() {
  return (
    <div className="bg-white rounded-xl shadow p-6">
      {/* Profile Header */}
      <div className="flex items-center space-x-4 mb-4">
        <img
          src="https://via.placeholder.com/80"
          alt="Business Logo"
          className="w-20 h-20 rounded-full object-cover border"
        />
        <div>
          <h2 className="text-xl font-bold text-gray-800">Business Name</h2>
          <p className="text-gray-500 text-sm">business@email.com</p>
        </div>
      </div>

      {/* Business Info */}
      <div className="space-y-2">
        <p className="text-gray-700">
          <span className="font-semibold">Industry:</span> Retail
        </p>
        <p className="text-gray-700">
          <span className="font-semibold">Location:</span> Hyderabad, India
        </p>
      </div>

      {/* Edit Button */}
      <button className="mt-6 w-full px-4 py-2 bg-blue-500 text-white rounded-lg hover:bg-blue-600 transition">
        Edit Profile
      </button>
    </div>
  );
}

export default ProfileSection;
