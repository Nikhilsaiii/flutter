import React, { useEffect, useState } from "react";
import { db } from "../firebase";
import {
  collection,
  onSnapshot,
  deleteDoc,
  doc,
  updateDoc,
} from "firebase/firestore";

function OfferList() {
  const [offers, setOffers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [editingId, setEditingId] = useState(null);
  const [editData, setEditData] = useState({});

  const categories = [
    "Food & Beverages",
    "Clothing",
    "Electronics",
    "Beauty & Wellness",
    "Home & Furniture",
    "Other",
  ];

  const discountTypes = ["Percentage (%)", "Flat Discount", "Free Item"];

  useEffect(() => {
    const unsub = onSnapshot(collection(db, "offers"), (snapshot) => {
      const offerData = snapshot.docs.map((doc) => ({
        id: doc.id,
        ...doc.data(),
      }));
      setOffers(offerData);
      setLoading(false);
    });

    return () => unsub();
  }, []);

  const handleDelete = async (id) => {
    if (window.confirm("Are you sure you want to delete this offer?")) {
      await deleteDoc(doc(db, "offers", id));
    }
  };

  const handleEdit = (offer) => {
    setEditingId(offer.id);
    setEditData(offer);
  };

  const handleSave = async (id) => {
    await updateDoc(doc(db, "offers", id), editData);
    setEditingId(null);
    setEditData({});
  };

  if (loading) {
    return <p>Loading offers...</p>;
  }

  return (
    <div style={{ marginTop: "2rem" }}>
      <h2 style={{ marginBottom: "1rem", fontSize: "1.5rem" }}>
        Available Offers
      </h2>
      {offers.length === 0 ? (
        <p>No offers yet.</p>
      ) : (
        <div style={{ display: "grid", gap: "1.5rem" }}>
          {offers.map((offer) => (
            <div
              key={offer.id}
              style={{
                border: "1px solid #ddd",
                borderRadius: "10px",
                padding: "1rem",
                background: "#fff",
                boxShadow: "0 2px 6px rgba(0,0,0,0.1)",
              }}
            >
              {editingId === offer.id ? (
                <div style={{ display: "grid", gap: "0.8rem" }}>
                  <input
                    type="text"
                    placeholder="Business Name"
                    value={editData.businessName || ""}
                    onChange={(e) =>
                      setEditData({ ...editData, businessName: e.target.value })
                    }
                    style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                  />

                  <input
                    type="text"
                    placeholder="Address"
                    value={editData.address || ""}
                    onChange={(e) =>
                      setEditData({ ...editData, address: e.target.value })
                    }
                    style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                  />

                  <select
                    value={editData.category || ""}
                    onChange={(e) =>
                      setEditData({ ...editData, category: e.target.value })
                    }
                    style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                  >
                    <option value="">Select Category</option>
                    {categories.map((cat, i) => (
                      <option key={i} value={cat}>
                        {cat}
                      </option>
                    ))}
                  </select>

                  <textarea
                    placeholder="Description"
                    value={editData.description || ""}
                    onChange={(e) =>
                      setEditData({ ...editData, description: e.target.value })
                    }
                    style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                  />

                  {/* Delivery Option */}
                  <label>
                    <input
                      type="checkbox"
                      checked={editData.deliveryAvailable || false}
                      onChange={(e) =>
                        setEditData({
                          ...editData,
                          deliveryAvailable: e.target.checked,
                        })
                      }
                    />{" "}
                    Delivery Available
                  </label>

                  {/* Special Offer Toggle */}
                  <label>
                    <input
                      type="checkbox"
                      checked={editData.specialOffer || false}
                      onChange={(e) =>
                        setEditData({
                          ...editData,
                          specialOffer: e.target.checked,
                        })
                      }
                    />{" "}
                    Special Offer
                  </label>

                  {/* Special Offer Extra Fields */}
                  {editData.specialOffer && (
                    <div
                      style={{
                        padding: "1rem",
                        border: "1px solid #eee",
                        borderRadius: "8px",
                        background: "#f9f9f9",
                        marginTop: "0.5rem",
                      }}
                    >
                      <h4>Special Offer Details</h4>

                      <input
                        type="text"
                        placeholder="Offer Title"
                        value={editData.offerTitle || ""}
                        onChange={(e) =>
                          setEditData({ ...editData, offerTitle: e.target.value })
                        }
                        style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc", marginTop: "6px" }}
                      />

                      <textarea
                        placeholder="Offer Description"
                        value={editData.offerDescription || ""}
                        onChange={(e) =>
                          setEditData({
                            ...editData,
                            offerDescription: e.target.value,
                          })
                        }
                        style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc", marginTop: "6px" }}
                      />

                      <div style={{ display: "flex", gap: "10px", marginTop: "6px" }}>
                        <input
                          type="date"
                          value={editData.offerStart || ""}
                          onChange={(e) =>
                            setEditData({ ...editData, offerStart: e.target.value })
                          }
                          style={{ flex: 1, padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                        />
                        <input
                          type="date"
                          value={editData.offerEnd || ""}
                          onChange={(e) =>
                            setEditData({ ...editData, offerEnd: e.target.value })
                          }
                          style={{ flex: 1, padding: "8px", borderRadius: "6px", border: "1px solid #ccc" }}
                        />
                      </div>

                      <select
                        value={editData.discountType || ""}
                        onChange={(e) =>
                          setEditData({
                            ...editData,
                            discountType: e.target.value,
                          })
                        }
                        style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc", marginTop: "6px" }}
                      >
                        <option value="">Select Discount Type</option>
                        {discountTypes.map((type, i) => (
                          <option key={i} value={type}>
                            {type}
                          </option>
                        ))}
                      </select>

                      <input
                        type="number"
                        placeholder="Discount Value"
                        value={editData.discountValue || ""}
                        onChange={(e) =>
                          setEditData({
                            ...editData,
                            discountValue: e.target.value,
                          })
                        }
                        style={{ padding: "8px", borderRadius: "6px", border: "1px solid #ccc", marginTop: "6px" }}
                      />
                    </div>
                  )}

                  <div style={{ display: "flex", gap: "10px", marginTop: "1rem" }}>
                    <button
                      onClick={() => handleSave(offer.id)}
                      style={{
                        padding: "8px 14px",
                        borderRadius: "6px",
                        border: "none",
                        background: "#4CAF50",
                        color: "#fff",
                        cursor: "pointer",
                      }}
                    >
                      Save
                    </button>
                    <button
                      onClick={() => setEditingId(null)}
                      style={{
                        padding: "8px 14px",
                        borderRadius: "6px",
                        border: "none",
                        background: "#ccc",
                        cursor: "pointer",
                      }}
                    >
                      Cancel
                    </button>
                  </div>
                </div>
              ) : (
                <div>
                  <h3>{offer.businessName}</h3>
                  <p>{offer.address}</p>
                  <p>{offer.category}</p>
                  <p>{offer.description}</p>

                  {offer.imageUrl && (
                    <img
                      src={offer.imageUrl}
                      alt="Offer"
                      style={{
                        width: "150px",
                        borderRadius: "8px",
                        marginBottom: "0.5rem",
                      }}
                    />
                  )}

                  <p>
                    Delivery: {offer.deliveryAvailable ? "Yes" : "No"} | Special
                    Offer: {offer.specialOffer ? "Yes" : "No"}
                  </p>

                  {offer.specialOffer && (
                    <div
                      style={{
                        marginTop: "0.5rem",
                        padding: "0.5rem",
                        background: "#f3f7ff",
                        borderRadius: "6px",
                        fontSize: "0.9rem",
                      }}
                    >
                      <strong>{offer.offerTitle}</strong>
                      <p>{offer.offerDescription}</p>
                      <p>
                        Valid: {offer.offerStart} → {offer.offerEnd}
                      </p>
                      <p>
                        {offer.discountType}: {offer.discountValue}
                      </p>
                    </div>
                  )}

                  <div style={{ marginTop: "0.8rem", display: "flex", gap: "10px" }}>
                    <button
                      onClick={() => handleEdit(offer)}
                      style={{
                        padding: "6px 12px",
                        borderRadius: "6px",
                        border: "none",
                        background: "#2196F3",
                        color: "#fff",
                        cursor: "pointer",
                      }}
                    >
                      Edit
                    </button>
                    <button
                      onClick={() => handleDelete(offer.id)}
                      style={{
                        padding: "6px 12px",
                        borderRadius: "6px",
                        border: "none",
                        background: "#f44336",
                        color: "#fff",
                        cursor: "pointer",
                      }}
                    >
                      Delete
                    </button>
                  </div>
                </div>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}

export default OfferList;
