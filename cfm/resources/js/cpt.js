// Class to asynchronously handle the lift order data given a lift order ID
class LiftOrder {
  constructor(liftOrderId, dataSource, renderForm) {
    this.objLiftOrder = {};
    this.objLiftOrder.liftOrderId = liftOrderId;
    this.objLiftOrder.liftTypeId = null;
    this.objLiftOrder.liftId = null;
    this.objLiftOrder.liftDeliveryDate = null;
    this.objLiftOrder.liftReturnDate = null;
    this.objLiftOrder.liftEstimatedCost = null;
    this.objLiftOrder.liftConfirmationNumber = null;
    this.objLiftOrder.liftNotes = null;
    this.getUrl = `../liftOrders.cfc?method=getLiftOrderDetails&liftOrderId=${this.objLiftOrder.liftOrderId}&returnFormat=json`;
    this.saveUrl = `../liftOrders.cfc?method=saveLiftOrderDetails&liftOrderId=${this.objLiftOrder.liftOrderId}&returnFormat=json`;
    this.deleteUrl = `../liftOrders.cfc?method=deleteLiftOrderDetails&liftOrderId=${this.objLiftOrder.liftOrderId}&returnFormat=json`;
    this.objLiftOrderFormElements = {};
    this.objLiftOrderFormElements.liftOrderId =
      document.getElementById("lift_order_id");
    this.objLiftOrderFormElements.liftTypeId =
      document.getElementById("lift_type_id");
    this.objLiftOrderFormElements.liftTypeIdHint =
      document.getElementById("lift_type_id_hint");
    this.objLiftOrderFormElements.liftId = document.getElementById("lift_id");
    this.objLiftOrderFormElements.liftIdHint =
      document.getElementById("lift_id_hint");
    this.objLiftOrderFormElements.liftDeliveryDate =
      document.getElementById("delivery_date");
    this.objLiftOrderFormElements.liftDeliveryDateHint =
      document.getElementById("delivery_date_hint");
    this.objLiftOrderFormElements.liftReturnDate =
      document.getElementById("return_date");
    this.objLiftOrderFormElements.liftReturnDateHint =
      document.getElementById("return_date_hint");
    this.objLiftOrderFormElements.liftEstimatedCost =
      document.getElementById("estimated_cost");
    this.objLiftOrderFormElements.liftConfirmationNumber =
      document.getElementById("confirmation_number");
    this.objLiftOrderFormElements.liftConfirmationNumberHint =
      document.getElementById("confirmation_number_hint");
    this.objLiftOrderFormElements.liftNotes = document.getElementById("notes");
    this.objLiftOrderFormElements.liftNotesHint =
      document.getElementById("notes_hint");
    this.objPostLiftOrder = {};
    this.objPostLiftOrder.liftOrderId = liftOrderId;
    this.objPostLiftOrder.liftTypeId = null;
    this.objPostLiftOrder.liftId = null;
    this.objPostLiftOrder.liftDeliveryDate = null;
    this.objPostLiftOrder.liftReturnDate = null;
    this.objPostLiftOrder.liftConfirmationNumber = null;
    this.objPostLiftOrder.liftNotes = null;
    this.objLiftOrderDivElements = {};
    this.objLiftOrderDivElements.liftTypeText =
      document.getElementById("lift_type_text");
    this.objLiftOrderDivElements.liftCompanyText =
      document.getElementById("lift_company_text");
    this.objLiftOrderDivElements.liftDeliveryDateText =
      document.getElementById("delivery_date_text");
    this.objLiftOrderDivElements.liftReturnDateText =
      document.getElementById("return_date_text");
    this.objLiftOrderDivElements.liftEstimatedCostText =
      document.getElementById("estimated_cost_text");
    this.objLiftOrderDivElements.liftConfirmationNumberText =
      document.getElementById("confirmation_number_text");
    this.objLiftOrderDivElements.liftNotesText =
      document.getElementById("notes_text");
    this.objLiftOrderDivElements.liftNotesBtn = document.getElementById(
      "submit_delete_lift_order_btn",
    );
    switch (dataSource) {
      case "dataBase": // retrieve form data from the database
        //Fetch the lift order data via ajax
        fetch(this.getUrl)
          .then((response) => {
            if (!response.ok) {
              throw new Error(`HTTP error! status: ${response.status}`);
            }
            return response.json();
          })
          .then((data) => {
            //Handle the response data
            if (data.STATUS == true) {
              if (renderForm == true) {
                //Clear the lift order form without setting default values for all form elements
                this.clearLiftOrderForm(false);
                //Populate objects with the data coming back from the server
                this.objLiftOrder.liftTypeId = data.PAYLOAD.LIFTTYPEID;
                this.objLiftOrder.liftId = data.PAYLOAD.LIFTID;
                this.objLiftOrder.liftDeliveryDate = data.PAYLOAD.DELIVERYDATE;
                this.objLiftOrder.liftReturnDate = data.PAYLOAD.RETURNDATE;
                this.objLiftOrder.liftEstimatedCost =
                  data.PAYLOAD.ESTIMATEDCOST;
                this.objLiftOrder.liftConfirmationNumber =
                  data.PAYLOAD.CONFIRMATIONNUMBER;
                this.objLiftOrder.liftNotes = data.PAYLOAD.NOTES;
                this.callPopulateLiftOrderForm(); // One of the many approaches to make the class variables accessible outside the class
              } else {
                //Present the data coming back from the server
                this.objLiftOrderDivElements.liftTypeText.textContent =
                  data.PAYLOAD.LIFTTYPENAME;
                this.objLiftOrderDivElements.liftCompanyText.textContent =
                  data.PAYLOAD.LIFTCOMPANYNAME +
                  " - " +
                  data.PAYLOAD.LIFTPRICEPERDAY +
                  "/day";
                this.objLiftOrderDivElements.liftDeliveryDateText.textContent =
                  data.PAYLOAD.DELIVERYDATE;
                this.objLiftOrderDivElements.liftReturnDateText.textContent =
                  data.PAYLOAD.RETURNDATE;
                this.objLiftOrderDivElements.liftEstimatedCostText.textContent =
                  data.PAYLOAD.ESTIMATEDCOST;
                this.objLiftOrderDivElements.liftConfirmationNumberText.textContent =
                  data.PAYLOAD.CONFIRMATIONNUMBER;
                this.objLiftOrderDivElements.liftNotesText.textContent =
                  data.PAYLOAD.NOTES;
                this.objLiftOrderDivElements.liftNotesBtn.dataset.liftOrderId =
                  data.PAYLOAD.LIFTORDERID;
              }
            } else {
              alert(data.MESSAGE);
            }
          })
          .catch((error) => {
            console.error("Fetch error:", error);
          });
        break;
      case "form":
        //Validate the data from the lift order form
        const isValidFormData = this.validateLiftOrderForm();
        if (isValidFormData == true) {
          //Fetch the saving lift order data method via ajax
          fetch(this.saveUrl, {
            method: "POST",
            headers: {
              "Content-Type": "application/json",
            },
            body: JSON.stringify(this.objPostLiftOrder),
          })
            .then((response) => {
              if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
              }
              return response.json();
            })
            .then((data) => {
              //Handle the response data
              if (data.STATUS == true) {
                location.reload();
              } else {
                //Clear the lift order form without setting default values for all form elements
                this.clearLiftOrderForm(false);
                // Show server side validation errors
                for (let i = 0; i < data.PAYLOAD.length; i++) {
                  document.getElementById(
                    data.PAYLOAD[i].HINTID.replace("_hint", ""),
                  ).style.borderColor = "red";
                  document.getElementById(data.PAYLOAD[i].HINTID).textContent =
                    data.PAYLOAD[i].MESSAGE;
                }
              }
            })
            .catch((error) => {
              console.error("Fetch error:", error);
            });
        } else {
          return false;
        }
        break;
      case "none":
        if (renderForm == true) {
          //Clear the lift order form and set default values for all form elements
          this.clearLiftOrderForm(true);
        } else {
          //Fetch the lift order data via ajax
          fetch(this.deleteUrl)
            .then((response) => {
              if (!response.ok) {
                throw new Error(`HTTP error! status: ${response.status}`);
              }
              return response.json();
            })
            .then((data) => {
              //Handle the response data
              if (data.STATUS == true) {
                console.log(data);
                location.reload();
              } else {
                alert(data.MESSAGE);
              }
            })
            .catch((error) => {
              console.error("Fetch error:", error);
            });
        }
        break;
      default:
        alert("no dataSource given");
    }
  }
  callPopulateLiftOrderForm() {
    populateLiftOrderForm(this.objLiftOrder);
  }
  validateLiftOrderForm() {
    // Function to perform a client side form validation
    let isValidFormData = true;
    //Validate a correct value selected for Lift Type
    if (this.objLiftOrderFormElements.liftTypeId.value == -1) {
      this.objLiftOrderFormElements.liftTypeId.style.borderColor = "red";
      this.objLiftOrderFormElements.liftTypeIdHint.textContent =
        'Please select a "Lift Type" option';
      isValidFormData = false;
    } else {
      this.objPostLiftOrder.liftTypeId =
        this.objLiftOrderFormElements.liftTypeId.value;
      this.objLiftOrderFormElements.liftTypeId.style.borderColor = "#ced4da";
      this.objLiftOrderFormElements.liftTypeIdHint.textContent = "\u00A0";
    }
    //Validate a correct value selected for Lift Company
    if (this.objLiftOrderFormElements.liftId.value == -1) {
      this.objLiftOrderFormElements.liftId.style.borderColor = "red";
      this.objLiftOrderFormElements.liftIdHint.textContent =
        'Please select a "Lift Company" option';
      isValidFormData = false;
    } else {
      this.objPostLiftOrder.liftId = this.objLiftOrderFormElements.liftId.value;
      this.objLiftOrderFormElements.liftId.style.borderColor = "#ced4da";
      this.objLiftOrderFormElements.liftIdHint.textContent = "\u00A0";
    }
    //Validate a correct value selected for Delivery Date
    if (this.objLiftOrderFormElements.liftDeliveryDate.value == "") {
      this.objLiftOrderFormElements.liftDeliveryDate.style.borderColor = "red";
      this.objLiftOrderFormElements.liftDeliveryDateHint.textContent =
        'Please select a "Delivery Date"';
      isValidFormData = false;
    } else {
      this.objPostLiftOrder.liftDeliveryDate =
        this.objLiftOrderFormElements.liftDeliveryDate.value;
      this.objLiftOrderFormElements.liftDeliveryDate.style.borderColor =
        "#ced4da";
      this.objLiftOrderFormElements.liftDeliveryDateHint.textContent = "\u00A0";
    }
    //Validate a correct value selected for Return Date
    if (this.objLiftOrderFormElements.liftReturnDate.value == "") {
      this.objLiftOrderFormElements.liftReturnDate.style.borderColor = "red";
      this.objLiftOrderFormElements.liftReturnDateHint.textContent =
        'Please select a "Return Date"';
      isValidFormData = false;
    } else {
      this.objPostLiftOrder.liftReturnDate =
        this.objLiftOrderFormElements.liftReturnDate.value;
      this.objLiftOrderFormElements.liftReturnDate.style.borderColor =
        "#ced4da";
      this.objLiftOrderFormElements.liftReturnDateHint.textContent = "\u00A0";
    }
    //Validate a correct value entered for Confirmation Number
    if (this.objLiftOrderFormElements.liftConfirmationNumber.value == "") {
      this.objLiftOrderFormElements.liftConfirmationNumber.style.borderColor =
        "red";
      this.objLiftOrderFormElements.liftConfirmationNumberHint.textContent =
        'Please enter a "Confirmation Number"';
      isValidFormData = false;
    } else {
      this.objPostLiftOrder.liftConfirmationNumber =
        this.objLiftOrderFormElements.liftConfirmationNumber.value;
      this.objLiftOrderFormElements.liftConfirmationNumber.style.borderColor =
        "#ced4da";
      this.objLiftOrderFormElements.liftConfirmationNumberHint.textContent =
        "\u00A0";
    }
    // Save the lift notes
    this.objPostLiftOrder.liftNotes =
      this.objLiftOrderFormElements.liftNotes.value;

    return isValidFormData;
  }
  clearLiftOrderForm(setDefaultValues) {
    // Set default values for all form elements
    if (setDefaultValues == true) {
      this.objLiftOrderFormElements.liftOrderId = -1;
      document.getElementById("lift_order_id").value = -1;
      this.objLiftOrderFormElements.liftTypeId.value = -1;
      this.objLiftOrderFormElements.liftId.value = -1;
      this.objLiftOrderFormElements.liftDeliveryDate.value = "";
      this.objLiftOrderFormElements.liftReturnDate.value = "";
      this.objLiftOrderFormElements.liftEstimatedCost.value = "";
      this.objLiftOrderFormElements.liftConfirmationNumber.value = "";
      this.objLiftOrderFormElements.liftNotes.value = "";
    }
    // Reset form styles
    const liftOrderForm = document.getElementById("lift_order_form");
    const liftOrderFormElements = liftOrderForm.elements;
    for (let i = 0; i < liftOrderFormElements.length; i++) {
      let liftOrderFormElement = liftOrderFormElements[i];
      liftOrderFormElement.style.borderColor = "#ced4da";
      if (liftOrderFormElement.id != "lift_order_id") {
        document.getElementById(liftOrderFormElement.id + "_hint").textContent =
          "\u00A0";
      }
    }
  }
} //class

/*******************************************/
/****** Edit lift order related code  ******/
/*******************************************/
const editLiftOrderModalContainer = document.getElementById(
  "edit_lift_order_modal_container",
);
const closeEditLiftOrderBtn = document.getElementById(
  "close_edit_lift_order_btn",
);
const liftTypeSelect = document.getElementById("lift_type_id");
const liftIdSelect = document.getElementById("lift_id");
const liftDeliveryDate = document.getElementById("delivery_date");
const liftReturnDate = document.getElementById("return_date");
const submitEditLiftOrderBtn = document.getElementById(
  "submit_edit_lift_order_btn",
);

// Add event listener to handle open lift order form
document.addEventListener("click", function (e) {
  const clickedBtn = e.target.closest("#open_edit_lift_order_btn");
  if (clickedBtn) {
    fnOpenEditLiftOrderModal(clickedBtn.dataset.liftOrderId);
  }
});

// Add event listener to handle close lift order form
closeEditLiftOrderBtn.addEventListener("click", fnCloseEditLiftOrderModal);

// Add event listener to handle submit lift order form
submitEditLiftOrderBtn.addEventListener("click", fnSubmitEditLiftOrderForm);

// Add event listener to handle the business rules associated to the lift type dropdown
liftTypeSelect.addEventListener("change", function () {
  fnFilterLiftCompanyOptions(liftTypeSelect.value); // Lift Company select must show the company name and rate for the type of lift previously selected
  document.getElementById("lift_id").value = -1; // Default the company selection
});

// Add event listener to calculate the lift cost when changing the lift company
liftIdSelect.addEventListener("change", function () {
  fnCalculateLiftCost();
});

// Add event listener to calculate the lift cost when changing the delivery date
liftDeliveryDate.addEventListener("input", function () {
  fnCalculateLiftCost();
});

// Add event listener to calculate the lift cost when changing the return date
liftReturnDate.addEventListener("input", function () {
  fnCalculateLiftCost();
});

// Function to open lift order modal form
function fnOpenEditLiftOrderModal(liftOrderId) {
  const objLiftOrder = new LiftOrder(liftOrderId, "dataBase", true);
  editLiftOrderModalContainer.style.display = "flex";
}

// Function to close lift order modal form
function fnCloseEditLiftOrderModal() {
  editLiftOrderModalContainer.style.display = "none";
}

// Handle close lift order modal form when clicking outside the content
editLiftOrderModalContainer.addEventListener("click", (e) => {
  if (e.target === editLiftOrderModalContainer) {
    fnCloseEditLiftOrderModal();
  }
});

// Handle close lift order modal form when pressing 'Esc' key
document.addEventListener("keydown", (e) => {
  if (
    e.key === "Escape" &&
    editLiftOrderModalContainer.style.display === "flex"
  ) {
    fnCloseEditLiftOrderModal();
  }
});

// Function to submit lift order modal form
function fnSubmitEditLiftOrderForm() {
  const liftOrderId = document.getElementById("lift_order_id").value;
  const objLiftOrder = new LiftOrder(liftOrderId, "form", true);
}

// Function to show relevant lift company options based on the type of lift previously selected
function fnFilterLiftCompanyOptions(liftTypeId) {
  const liftCompanySelect = document.getElementById("lift_id");
  for (let i = liftCompanySelect.options.length - 1; i >= 0; i--) {
    const currentLiftCompanyOption = liftCompanySelect.options[i];
    if (
      currentLiftCompanyOption.dataset.liftTypeId != liftTypeId &&
      currentLiftCompanyOption.value != -1
    ) {
      currentLiftCompanyOption.style.display = "none";
    } else {
      currentLiftCompanyOption.style.display = "block";
    }
  }
}

// Function to calculate the lift cost depending on the selected lift company
function fnCalculateLiftCost() {
  // Gather the data to perform the calculation
  const selectLiftId = document.getElementById("lift_id");
  const selectedLiftId = selectLiftId.selectedIndex;
  const selectedLiftCost =
    selectLiftId.options[selectedLiftId].dataset.liftPricePerDay;
  const datePickerDeliveryDate = document.getElementById("delivery_date");
  const datePickerReturnDate = document.getElementById("return_date");
  const hintReturnDate = document.getElementById("return_date_hint");
  const liftDeliveryDate = new Date(datePickerDeliveryDate.value);
  const liftReturnDate = new Date(datePickerReturnDate.value);
  const usDollar = new Intl.NumberFormat("en-US", {
    style: "currency",
    currency: "USD",
  });
  if (isValidDate(liftDeliveryDate) && isValidDate(liftReturnDate)) {
    const timeDeliveryDate = liftDeliveryDate.getTime();
    const timeReturnDate = liftReturnDate.getTime();
    const dateDiffInMilliseconds = timeReturnDate - timeDeliveryDate;
    if (dateDiffInMilliseconds >= 0) {
      const oneDayInMilliseconds = 1000 * 60 * 60 * 24;
      const dateDiffInDays = dateDiffInMilliseconds / oneDayInMilliseconds;
      const liftCost = (dateDiffInDays + 1) * selectedLiftCost;
      document.getElementById("estimated_cost").value =
        usDollar.format(liftCost);
      datePickerReturnDate.style.borderColor = "#ced4da";
      hintReturnDate.textContent = "\u00A0";
    } else {
      const liftCost = 0.0;
      document.getElementById("estimated_cost").value =
        usDollar.format(liftCost);
      datePickerReturnDate.style.borderColor = "red";
      hintReturnDate.textContent =
        '"Return Date" is set before "Delivery Date"';
    }
  } else {
    const liftCost = 0.0;
    document.getElementById("estimated_cost").value = usDollar.format(liftCost);
  }
}

// Function to check if a given date is valid or not
function isValidDate(date) {
  return date instanceof Date && !isNaN(date);
}

// Function to populate lift order modal form
function populateLiftOrderForm(objLiftOrder) {
  document.getElementById("lift_order_id").value = objLiftOrder.liftOrderId; // Set lift order Id
  document.getElementById("lift_type_id").value = objLiftOrder.liftTypeId; // Set stored lift type id
  fnFilterLiftCompanyOptions(objLiftOrder.liftTypeId); // Lift Company select must show the company name and rate for the type of lift previously selected
  document.getElementById("lift_id").value = objLiftOrder.liftId; // Set stored lift id
  document.getElementById("delivery_date").value =
    objLiftOrder.liftDeliveryDate; // Set stored delivery date
  document.getElementById("return_date").value = objLiftOrder.liftReturnDate; // Set stored return date
  document.getElementById("estimated_cost").value =
    objLiftOrder.liftEstimatedCost; // Set stored estimated cost
  document.getElementById("confirmation_number").value =
    objLiftOrder.liftConfirmationNumber; // Set stored confirmation number
  document.getElementById("notes").value = objLiftOrder.liftNotes; // Set stored notes
}

/*************************************/
/****** New order related code  ******/
/*************************************/
const newLiftOrderModalBtn = document.getElementById("open_new_lift_order_btn");

// Add event listener to handle "create new lift order" form when clicking on new lift order button
newLiftOrderModalBtn.addEventListener("click", fnNewLiftOrderModal);

// Function to open edit lift order modal
function fnNewLiftOrderModal() {
  const objLiftOrder = new LiftOrder(-1, "none", true);
  editLiftOrderModalContainer.style.display = "flex";
}

/*********************************************/
/****** Delete lift order related code  ******/
/*********************************************/
const deleteLiftOrderModalContainer = document.getElementById(
  "delete_lift_order_modal_container",
);
const closeDeleteLiftOrderBtn = document.getElementById(
  "close_delete_lift_order_btn",
);
const submitDeleteLiftOrderBtn = document.getElementById(
  "submit_delete_lift_order_btn",
);

// Add event listener to handle open delete lift order modal
document.addEventListener("click", function (e) {
  const clickedBtn = e.target.closest("#open_delete_lift_order_btn");
  if (clickedBtn) {
    fnOpenDeleteLiftOrderModal(clickedBtn.dataset.liftOrderId);
  }
});

// Add event listener to handle close delete lift order modal
closeDeleteLiftOrderBtn.addEventListener("click", fnCloseDeleteLiftOrderModal);

// Add event listener to handle submit delete lift order modal
submitDeleteLiftOrderBtn.addEventListener(
  "click",
  fnSubmitDeleteLiftOrderModal,
);

// Function to open delete lift order modal
function fnOpenDeleteLiftOrderModal(liftOrderId) {
  const objLiftOrder = new LiftOrder(liftOrderId, "dataBase", false);
  deleteLiftOrderModalContainer.style.display = "flex";
}

// Function to close delete lift order modal
function fnCloseDeleteLiftOrderModal() {
  deleteLiftOrderModalContainer.style.display = "none";
}

// Handle close delete lift order modal when clicking outside the content
deleteLiftOrderModalContainer.addEventListener("click", (e) => {
  if (e.target === deleteLiftOrderModalContainer) {
    fnCloseDeleteLiftOrderModal();
  }
});

// Handle close delete lift order modal when pressing 'Esc' key
document.addEventListener("keydown", (e) => {
  if (
    e.key === "Escape" &&
    deleteLiftOrderModalContainer.style.display === "flex"
  ) {
    fnCloseDeleteLiftOrderModal();
  }
});

// Function to submit delete lift order modal
function fnSubmitDeleteLiftOrderModal() {
  const liftOrderId = document.getElementById("submit_delete_lift_order_btn")
    .dataset.liftOrderId;
  const objLiftOrder = new LiftOrder(liftOrderId, "none", false);
}
