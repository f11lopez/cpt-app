<!DOCTYPE html>
  <html lang="en">
  <head>
    <title>CPT - Lift Orders</title>
    <meta charSet="UTF-8"/>
    <meta http-equiv="X-UA-Compatible" content="IE-edge"/>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <meta name="description" content="Ability to add, edit, or delete a lift order">
    <link rel="icon" type="image/png" sizes="32x32" href="./resources/img/favicon-32x32.png">
    <link rel="icon" type="image/png" sizes="16x16" href="./resources/img/favicon-16x16.png">
    <link rel="shortcut icon" href="./resources/img/favicon.ico">
    <link rel="stylesheet" href="./resources/css/cpt.css">
    <script src="./resources/js/cpt.js" defer></script>
  </head>
  <body>

    <cfset objLiftOrders = createObject("component", "liftOrders")>
    <cfset liftOrders = objLiftOrders.getLiftOrders()>
    <cfset liftTypes = objLiftOrders.getLiftTypes()>
    <cfset liftCompanies = objLiftOrders.getLiftCompaniesByTypeId()>

    <table>
      <caption>
        <div class="table-caption">
          <span class="table-title">Lift Orders</span>
          <button class="btn btn-add"id="open_new_lift_order_btn">+ New Order</button>
        </div>
      </caption>
      <thead>
        <tr>
          <th>Confirmation #</th>
          <th>Lift Type</th>
          <th>Company</th>
          <th>Delivery Date</th>
          <th>Return Date</th>
          <th>Cost</th>
          <th>Notes</th>
          <th>Actions</th>
        </tr>
      </thead>
      <tbody>
        <cfoutput query="liftOrders">
          <tr>
            <td class="td-lift-confirmation-number">#liftOrders.confirmationNumber#</td>
            <td class="td-lift-type">#reReplace(lCase(liftOrders.type), "\b(\w)", "\u\1", "ALL")#</td>
            <td>
              <span class="td-company-name">#liftOrders.name#</span>
              <span class="td-company-telephone">#liftOrders.telephone#</span>
            </td>
            <td>#dateFormat(liftOrders.deliveryDate, 'mmm dd, yyyy')#</td>
            <td>#dateFormat(liftOrders.returnDate, 'mmm dd, yyyy')#</td>
            <td class="td-lift-cost">#dollarFormat(liftOrders.costOfRental)#</td>
            <td class="td-lift-notes">#liftOrders.notes#</td>
            <td>
              <button class="btn btn-edit-table" data-lift-order-id="#liftOrders.liftOrderId#" id="open_edit_lift_order_btn">Edit</button>
              &nbsp;<button class="btn btn-delete-table" data-lift-order-id="#liftOrders.liftOrderId#" id="open_delete_lift_order_btn">Delete</button>
            </td>
          </tr>
        </cfoutput>
      </tbody>
    </table>
    <!--- Modal for editing lift order --->
    <div id="edit_lift_order_modal_container" class="lift-order-modal-container">
      <div class="lift-order-modal-wrapper">
        <div class="lift-order-modal-header">
          <span id="close_edit_lift_order_btn">&times;</span>
        </div>
        <div class="edit-lift-order-modal-body">
          <h2>Lift Order Form</h2>
          <form id="lift_order_form" class="lift-order-form">
            <input type="hidden" id="lift_order_id" value="-1">
            <div class="form-group">
              <label class="required-field" for="lift_type_id">Lift Type</label>
              <select class="form-field" id="lift_type_id" required />
                <option value="-1" selected="selected">Select lift type</option>
                <cfoutput query="liftTypes">
                  <option value="#liftTypes.id#">#reReplace(lCase(liftTypes.type), "\b(\w)", "\u\1", "ALL")#</option>
                </cfoutput>
              </select>
              <small class="form-hint" id="lift_type_id_hint">&nbsp;</small>
            </div>
            <div class="form-group">
              <label class="required-field" for="lift_id">Lift Company</label>
              <select class="form-field" id="lift_id" required />
                <option value="-1" data-lift-price-per-day="000.0000" selected="selected">Select a company</option>
                <cfoutput query="liftCompanies">
                  <option value="#liftCompanies.liftId#" data-lift-price-per-day="#liftCompanies.pricePerDay#" data-lift-type-id="#liftCompanies.liftTypeId#">#reReplace(LCase(liftCompanies.companyName), "\b(\w)", "\u\1", "ALL")# - #dollarFormat(liftCompanies.pricePerDay)#/day</option>
                </cfoutput>
              </select>
              <small class="form-hint" id="lift_id_hint">&nbsp;</small>
            </div>
            <div class="form-row">
              <div class="form-group">
                <label class="required-field" for="delivery_date">Delivery Date</label>
                <input class="form-field" type="date" id="delivery_date" value="" required />
                <small class="form-hint" id="delivery_date_hint">&nbsp;</small>
              </div>
              <div class="form-group">
                <label class="required-field" for="return_date">Return Date</label>
                <input class="form-field" type="date" id="return_date" value="" required />
                <small class="form-hint" id="return_date_hint">&nbsp;</small>
              </div>
            </div>
            <div class="form-group">
              <label for="estimated_cost">Estimated Cost</label>
              <input class="form-field" type="text" id="estimated_cost" value="" placeholder="0.00" disabled />
              <small class="form-hint" id="estimated_cost_hint">&nbsp;</small>
            </div>
            <div class="form-group">
              <label class="required-field" for="confirmation_number">Confirmation Number</label>
              <input class="form-field" type="text" id="confirmation_number" value="" required />
              <small class="form-hint" id="confirmation_number_hint">&nbsp;</small>
            </div>
            <div class="form-group">
              <label for="notes">Notes</label>
              <textarea class="form-field" id="notes" rows="5" cols="45" value=""></textarea>
              <small class="form-hint" id="notes_hint">&nbsp;</small>
            </div>
          </form>
        </div>
        <div class="lift-order-modal-footer">
          <button class="btn btn-submit-modal" id="submit_edit_lift_order_btn">Submit Order</button>
        </div>
      </div>
    </div>
    <!--- Modal for deleting lift order --->
    <div id="delete_lift_order_modal_container" class="lift-order-modal-container">
      <div class="lift-order-modal-wrapper">
        <div class="lift-order-modal-header">
          <span id="close_delete_lift_order_btn">&times;</span>
        </div>
        <div class="delete-lift-order-modal-body">
          <h2>Are you sure you want to delete the order?</h2>
          <div class="delete-group">
            <div class="delete-title">Lift Type</div>
            <div class="delete-value" id="lift_type_text">&nbsp;</div>
          </div>
          <div class="delete-group">
            <div class="delete-title">Lift Company</div>
            <div class="delete-value"id="lift_company_text">&nbsp;</div>
          </div>
          <div class="delete-row">
            <div class="delete-group">
              <div class="delete-title">Delivery Date</div>
              <div class="delete-value" id="delivery_date_text">&nbsp;</div>
            </div>
            <div class="delete-group">
              <div class="delete-title">Return Date</div>
              <div class="delete-value" id="return_date_text">&nbsp;</div>
            </div>
          </div>
          <div class="delete-group">
            <div class="delete-title">Estimated Cost</div>
            <div class="delete-value" id="estimated_cost_text">&nbsp;</div>
          </div>
          <div class="delete-group">
            <div class="delete-title">Confirmation Number</div>
            <div class="delete-value" id="confirmation_number_text">&nbsp;</div>
          </div>
          <div class="delete-group">
            <div class="delete-title">Notes</div>
            <div class="delete-value" id="notes_text">&nbsp;</div>
          </div>
          <div class="lift-order-modal-footer">
            <button class="btn btn-delete-modal" id="submit_delete_lift_order_btn" data-lift-order-id="">Delete Order</button>
          </div>
        </div>
      </div>
    </div>
  </body>
</html>