import OfferForm from "./OfferForm";
import OfferList from "./OfferList";

function BusinessDashboard() {
  const businessId = "CoMTt3bEvGebyJcQgRj"; // Example from your Firestore screenshot

  return (
    <div>
      <h2>Business Dashboard</h2>
      <OfferForm businessId={businessId} />
      <OfferList businessId={businessId} />
    </div>
  );
}

export default BusinessDashboard;
