import React, { useState } from "react";
import { db, storage } from "../firebase";
import { collection, addDoc, serverTimestamp } from "firebase/firestore";
import { ref, uploadBytesResumable, getDownloadURL } from "firebase/storage";
import imageCompression from "browser-image-compression";

function OfferForm() {
  const [businessName, setBusinessName] = useState("");
  const [address, setAddress] = useState("");
  const [category, setCategory] = useState("");
  const [description, setDescription] = useState("");
  const [imageUrl, setImageUrl] = useState("");
  const [uploading, setUploading] = useState(false);
  const [uploadProgress, setUploadProgress] = useState(0);

  // Delivery
  const [deliveryAvailable, setDeliveryAvailable] = useState(null); // null = not chosen yet
  const [deliveryInstructions, setDeliveryInstructions] = useState("");

  // Special Offer
  const [specialOffer, setSpecialOffer] = useState(null);
  const [offerTitle, setOfferTitle] = useState("");
  const [offerDesc, setOfferDesc] = useState("");
  const [offerStart, setOfferStart] = useState("");
  const [offerEnd, setOfferEnd] = useState("");
  const [discountType, setDiscountType] = useState("");
  const [discountValue, setDiscountValue] = useState("");

  const categories = [
    "Restaurants",
    "Groceries",
    "Clothing",
    "Electronics",
    "Salon",
    "Pharmacy",
    "Travel",
    "Cafe",
  ];

  const deliveryCategories = ["Restaurants", "Groceries", "Clothing"];

  // 🔹 Handle image upload with compression
  const handleImageUpload = async (file) => {
    if (!file) return;
    setUploading(true);

    try {
      const options = { maxSizeMB: 1, maxWidthOrHeight: 800, useWebWorker: true };
      const compressedFile = await imageCompression(file, options);

      const storageRef = ref(storage, `offers/${Date.now()}-${compressedFile.name}`);
      const uploadTask = uploadBytesResumable(storageRef, compressedFile);

      uploadTask.on(
        "state_changed",
        (snapshot) => {
          const progress = (snapshot.bytesTransferred / snapshot.totalBytes) * 100;
          setUploadProgress(progress);
        },
        (error) => {
          console.error("❌ Upload error:", error);
          setUploading(false);
        },
        async () => {
          const downloadURL = await getDownloadURL(uploadTask.snapshot.ref);
          setImageUrl(downloadURL);
          setUploading(false);
          setUploadProgress(0);
        }
      );
    } catch (error) {
      console.error("❌ Compression error:", error);
      setUploading(false);
    }
  };

  const handleFileSelect = (e) => {
    const file = e.target.files[0];
    if (file) handleImageUpload(file);
  };

  const handleDrop = (e) => {
    e.preventDefault();
    const file = e.dataTransfer.files[0];
    if (file) handleImageUpload(file);
  };

  const handleSubmit = async (e) => {
    e.preventDefault();

    try {
      await addDoc(collection(db, "offers"), {
        businessName,
        address,
        category,
        description,
        imageUrl,
        deliveryAvailable,
        deliveryInstructions,
        specialOffer,
        offerTitle,
        offerDesc,
        offerStart,
        offerEnd,
        discountType,
        discountValue,
        createdAt: serverTimestamp(),
      });

      console.log("✅ Offer added successfully");

      // Reset
      setBusinessName("");
      setAddress("");
      setCategory("");
      setDescription("");
      setImageUrl("");
      setDeliveryAvailable(null);
      setDeliveryInstructions("");
      setSpecialOffer(null);
      setOfferTitle("");
      setOfferDesc("");
      setOfferStart("");
      setOfferEnd("");
      setDiscountType("");
      setDiscountValue("");
    } catch (error) {
      console.error("❌ Error adding offer:", error);
    }
  };

  return (
    <form
      onSubmit={handleSubmit}
      style={{
        marginBottom: "2rem",
        padding: "1.5rem",
        border: "1px solid #ddd",
        borderRadius: "12px",
        background: "#fff",
        boxShadow: "0 4px 12px rgba(0,0,0,0.08)",
        maxWidth: "650px",
      }}
    >
      <h2 style={{ marginBottom: "1rem", color: "#333" }}>📝 Post a New Offer</h2>

      {/* Business Name */}
      <label style={{ fontWeight: "bold" }}>Business Name</label>
      <input
        type="text"
        value={businessName}
        onChange={(e) => setBusinessName(e.target.value)}
        required
        style={{ width: "100%", padding: "0.6rem", marginBottom: "1rem", borderRadius: "6px", border: "1px solid #ccc" }}
      />

      {/* Address */}
      <label style={{ fontWeight: "bold" }}>Address</label>
      <input
        type="text"
        value={address}
        onChange={(e) => setAddress(e.target.value)}
        required
        style={{ width: "100%", padding: "0.6rem", marginBottom: "1rem", borderRadius: "6px", border: "1px solid #ccc" }}
      />

      {/* Category */}
      <label style={{ fontWeight: "bold" }}>Category</label>
      <select
        value={category}
        onChange={(e) => setCategory(e.target.value)}
        required
        style={{ width: "100%", padding: "0.6rem", marginBottom: "1rem", borderRadius: "6px", border: "1px solid #ccc" }}
      >
        <option value="">Select Category</option>
        {categories.map((cat) => (
          <option key={cat} value={cat}>
            {cat}
          </option>
        ))}
      </select>

      {/* Offer Description */}
      <label style={{ fontWeight: "bold" }}>Offer Description</label>
      <textarea
        value={description}
        onChange={(e) => setDescription(e.target.value)}
        required
        style={{ width: "100%", padding: "0.6rem", marginBottom: "1rem", borderRadius: "6px", border: "1px solid #ccc", minHeight: "80px" }}
      />

      {/* Upload */}
      <label style={{ fontWeight: "bold" }}>Upload Offer Image</label>
      <div
        onDrop={handleDrop}
        onDragOver={(e) => e.preventDefault()}
        style={{
          border: "2px dashed gray",
          borderRadius: "8px",
          padding: "1rem",
          marginBottom: "1rem",
          textAlign: "center",
          cursor: "pointer",
        }}
      >
        {uploading ? (
          <p>Uploading... {uploadProgress.toFixed(0)}%</p>
        ) : imageUrl ? (
          <img src={imageUrl} alt="Uploaded" style={{ width: "200px", marginTop: "0.5rem", borderRadius: "6px" }} />
        ) : (
          <p>Drag & drop an image here or click below</p>
        )}
      </div>
      <input type="file" accept="image/*" onChange={handleFileSelect} style={{ marginBottom: "1rem" }} />

      {/* Delivery Option */}
      {deliveryCategories.includes(category) && (
        <div style={{ marginBottom: "1rem" }}>
          <label style={{ fontWeight: "bold" }}>Delivery Available?</label>
          <div>
            <button
              type="button"
              onClick={() => setDeliveryAvailable(true)}
              style={{
                marginRight: "10px",
                padding: "6px 12px",
                background: deliveryAvailable ? "#4caf50" : "#e0e0e0",
                color: deliveryAvailable ? "#fff" : "#333",
                border: "none",
                borderRadius: "6px",
              }}
            >
              Yes
            </button>
            <button
              type="button"
              onClick={() => setDeliveryAvailable(false)}
              style={{
                padding: "6px 12px",
                background: deliveryAvailable === false ? "#f44336" : "#e0e0e0",
                color: deliveryAvailable === false ? "#fff" : "#333",
                border: "none",
                borderRadius: "6px",
              }}
            >
              No
            </button>
          </div>
          {deliveryAvailable && (
            <textarea
              placeholder="Enter delivery instructions..."
              value={deliveryInstructions}
              onChange={(e) => setDeliveryInstructions(e.target.value)}
              style={{
                width: "100%",
                padding: "0.6rem",
                marginTop: "0.8rem",
                borderRadius: "6px",
                border: "1px solid #ccc",
                minHeight: "60px",
              }}
            />
          )}
        </div>
      )}

      {/* Special Offer Option */}
      <div style={{ marginBottom: "1rem" }}>
        <label style={{ fontWeight: "bold" }}>Special Offer?</label>
        <div>
          <button
            type="button"
            onClick={() => setSpecialOffer(true)}
            style={{
              marginRight: "10px",
              padding: "6px 12px",
              background: specialOffer ? "#4caf50" : "#e0e0e0",
              color: specialOffer ? "#fff" : "#333",
              border: "none",
              borderRadius: "6px",
            }}
          >
            Yes
          </button>
          <button
            type="button"
            onClick={() => setSpecialOffer(false)}
            style={{
              padding: "6px 12px",
              background: specialOffer === false ? "#f44336" : "#e0e0e0",
              color: specialOffer === false ? "#fff" : "#333",
              border: "none",
              borderRadius: "6px",
            }}
          >
            No
          </button>
        </div>

        {specialOffer && (
          <div style={{ marginTop: "1rem" }}>
            <label>Offer Title</label>
            <input
              type="text"
              value={offerTitle}
              onChange={(e) => setOfferTitle(e.target.value)}
              style={{ width: "100%", marginBottom: "0.5rem", padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc" }}
            />

            <label>Offer Description</label>
            <textarea
              value={offerDesc}
              onChange={(e) => setOfferDesc(e.target.value)}
              style={{ width: "100%", marginBottom: "0.5rem", padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc", minHeight: "60px" }}
            />

            <label>Offer Validity</label>
            <div style={{ display: "flex", gap: "1rem", marginBottom: "0.5rem" }}>
              <input type="date" value={offerStart} onChange={(e) => setOfferStart(e.target.value)} style={{ flex: 1, padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc" }} />
              <input type="date" value={offerEnd} onChange={(e) => setOfferEnd(e.target.value)} style={{ flex: 1, padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc" }} />
            </div>

            <label>Discount Type</label>
            <select
              value={discountType}
              onChange={(e) => setDiscountType(e.target.value)}
              style={{ width: "100%", marginBottom: "0.5rem", padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc" }}
            >
              <option value="">Select</option>
              <option value="Percentage">Percentage (%)</option>
              <option value="Flat">Flat Discount</option>
              <option value="Free Item">Free Item</option>
            </select>

            <label>Discount Value</label>
            <input
              type="number"
              value={discountValue}
              onChange={(e) => setDiscountValue(e.target.value)}
              style={{ width: "100%", marginBottom: "0.5rem", padding: "0.6rem", borderRadius: "6px", border: "1px solid #ccc" }}
            />
          </div>
        )}
      </div>

      {/* Submit */}
      <button
        type="submit"
        disabled={uploading}
        style={{
          padding: "0.7rem 1.2rem",
          background: "#2196f3",
          color: "#fff",
          border: "none",
          borderRadius: "6px",
          cursor: uploading ? "not-allowed" : "pointer",
        }}
      >
        {uploading ? "Uploading..." : "Add Offer"}
      </button>
    </form>
  );
}

export default OfferForm;
