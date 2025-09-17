import React from "react";
import { auth } from "../firebase";
import { signOut } from "firebase/auth";
import { useNavigate } from "react-router-dom";

import OfferForm from "../components/OfferForm";
import OfferList from "../components/OfferList";

function Dashboard() {
  const navigate = useNavigate();

  const handleLogout = async () => {
    await signOut(auth);
    navigate("/");
  };

  return (
    <div style={{ padding: "2rem" }}>
      <h1>Business Dashboard</h1>
      <p>Welcome, here you can post your offers 🎉</p>

      {/* Offer Form */}
      <OfferForm />

      <hr />

      {/* Offer List */}
      <OfferList />

      <button onClick={handleLogout} style={{ marginTop: "20px" }}>
        Logout
      </button>
    </div>
  );
}

export default Dashboard;
