<!---
This component should handle the basic CRUD functions for a lift order
- Create
- Read
- Update
- Delete

Any other helper functions you need to complete the task
--->

<cfcomponent output="false">

  <cfset this.datasourceName = "cpt">

  <cffunction name="getLiftOrders" access="public" returntype="query" hint="I return a query containig all stored list orders">
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfquery name="local.liftOrders" datasource="#arguments.datasourceName#">
      SELECT  lo.id AS liftOrderId
              , lo.confirmationNumber
              , REPLACE(lt.type, '_', ' ') AS type
              , lc.name
              , lc.telephone
              , lo.deliveryDate
              , lo.returnDate
              , ((DATEDIFF(DAY, lo.deliveryDate, lo.returnDate) + 1) * l.pricePerDay) AS costOfRental
              , lo.notes
      FROM LiftOrders AS lo
      LEFT JOIN Lifts AS l ON lo.liftId = l.id
      LEFT JOIN LiftTypes AS lt ON l.liftTypeId = lt.id
      LEFT JOIN LiftCompanies AS lc ON l.liftCompanyId = lc.id
      ORDER BY deliveryDate
    </cfquery>

    <cfreturn local.liftOrders />
  </cffunction>

  <cffunction name="getLiftTypes" access="public" returntype="query" hint="I return a query containig all stored lift types">
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfquery name="local.liftTypes" datasource="#arguments.datasourceName#">
      SELECT  lt.id
              , REPLACE(lt.type, '_', ' ') AS type
              , lt.description
      FROM LiftTypes AS lt
      ORDER BY type
    </cfquery>

    <cfreturn local.liftTypes />
  </cffunction>

  <cffunction name="getLiftCompaniesByTypeId" access="public" returntype="query" hint="I return a query containig all stored lift companies">
    <cfargument name="liftTypeId" type="numeric" required="false" />
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfquery name="local.liftCompanies" datasource="#arguments.datasourceName#">
      SELECT  l.id AS liftId
              , l.liftTypeId AS liftTypeId
              , l.liftCompanyId
              , l.pricePerDay
              , lc.id AS companyId
              , lc.name AS companyName
              , lc.telephone AS companyTelephone
              , REPLACE(lt.type, '_', ' ') AS liftType
      FROM Lifts AS l
      LEFT JOIN LiftTypes AS lt ON l.liftTypeId = lt.id
      LEFT JOIN LiftCompanies AS lc ON l.liftCompanyId = lc.id
      <cfif structKeyExists(arguments, 'liftTypeId')>
        WHERE l.liftTypeId = <cfqueryparam value="#arguments.liftTypeId#" cfsqltype="CF_SQL_INTEGER">
      </cfif>
      ORDER BY lc.id
    </cfquery>

    <cfreturn local.liftCompanies />
  </cffunction>

  <cffunction name="getLiftOrderDetails" access="remote" returnType="struct" hint="I return a struct with the details of a lift order">
    <cfargument name="liftOrderId" type="numeric" required="true" />
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfset var liftOrderDetails = structNew()>
    <cfset liftOrderDetails.status = true>
    <cfset liftOrderDetails.message = "Lift order retrieved ok">
    <cfset liftOrderDetails.payload = structNew()>

    <cftry>
      <cfquery name="local.liftOrderData" datasource="#arguments.datasourceName#">
        SELECT  lo.id AS liftOrderId
                , lo.liftId
                , l.liftTypeId
                , REPLACE(lt.type, '_', ' ') AS liftTypeName
                , lc.name AS liftCompanyName
                , lc.telephone AS liftCompanyTelephone
                , l.pricePerDay
                , lo.deliveryDate
                , lo.returnDate
                , ((DATEDIFF(DAY, lo.deliveryDate, lo.returnDate) + 1) * l.pricePerDay) AS estimatedCost
                , lo.confirmationNumber
                , lo.notes
        FROM LiftOrders AS lo
        LEFT JOIN Lifts AS l ON lo.liftId = l.id
        LEFT JOIN LiftTypes AS lt ON l.liftTypeId = lt.id
        LEFT JOIN LiftCompanies AS lc ON l.liftCompanyId = lc.id
        WHERE lo.id = <cfqueryparam value="#arguments.liftOrderId#" cfsqltype="CF_SQL_INTEGER">
      </cfquery>
      <cfif local.liftOrderData.recordCount>
        <cfset liftOrderDetails.payload.liftOrderId = local.liftOrderData.liftOrderId>
        <cfset liftOrderDetails.payload.liftId = local.liftOrderData.liftId>
        <cfset liftOrderDetails.payload.liftTypeId = local.liftOrderData.liftTypeId>
        <cfset liftOrderDetails.payload.liftTypeName = #reReplace(lCase(local.liftOrderData.liftTypeName), "\b(\w)", "\u\1", "ALL")#>
        <cfset liftOrderDetails.payload.liftCompanyName = local.liftOrderData.liftCompanyName>
        <cfset liftOrderDetails.payload.liftCompanyTelephone = local.liftOrderData.liftCompanyTelephone>
        <cfset liftOrderDetails.payload.liftPricePerDay = #dollarFormat(local.liftOrderData.pricePerDay)#>
        <cfset liftOrderDetails.payload.deliveryDate = dateFormat(local.liftOrderData.deliveryDate, 'yyyy-MM-dd')>
        <cfset liftOrderDetails.payload.returnDate = dateFormat(local.liftOrderData.returnDate, 'yyyy-MM-dd')>
        <cfset liftOrderDetails.payload.estimatedCost = #dollarFormat(local.liftOrderData.estimatedCost)#>
        <cfset liftOrderDetails.payload.confirmationNumber = local.liftOrderData.confirmationNumber>
        <cfset liftOrderDetails.payload.notes = trim(jsStringFormat(local.liftOrderData.notes))>
      <cfelse>
          <cfset liftOrderDetails.status  = false>
          <cfset liftOrderDetails.message = "Error on function 'getLiftOrderDetails()': no records found for the given lift order">
      </cfif>
      <cfcatch type="any">
        <cfset liftOrderDetails.status  = false>
        <cfset liftOrderDetails.message = "Error on function 'getLiftOrderDetails()': #cfcatch.message#">
      </cfcatch>
    </cftry>

    <cfreturn liftOrderDetails />
  </cffunction>

  <cffunction name="saveLiftOrderDetails" access="remote" returnType="struct" hint="I return a struct with the details of a lift order">
    <cfargument name="liftOrderId" type="numeric" required="true" />
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfset var liftOrderSavingDetails = structNew()>
    <cfset liftOrderSavingDetails.status = true>
    <cfset liftOrderSavingDetails.message = "Lift order saved ok">
    <cfset liftOrderSavingDetails.payload = arrayNew(1)>

    <cfset liftOrderData = deserializeJSON(getHTTPRequestData().content)>
    <cfset isValidLiftOrderData = this.validateLiftOrderData(liftOrderData)>

    <cfif not isValidLiftOrderData.status>
      <cfset liftOrderSavingDetails.status = false>
      <cfset liftOrderSavingDetails.message = "Errors saving lift order">
      <cfset liftOrderSavingDetails.payload = isValidLiftOrderData.error>
    <cfelse>
      <cftry>
        <cfif liftOrderData.liftOrderId eq -1>
          <cfquery name="local.saveLiftOrderData" result="local.saveLiftOrderDataResult" datasource="#arguments.datasourceName#">
            INSERT INTO LiftOrders (liftId, deliveryDate, returnDate, confirmationNumber, notes)
            VALUES      (
                          <cfqueryparam value='#liftOrderData.liftId#' cfsqltype='CF_SQL_INTEGER'>
                          , <cfqueryparam value='#liftOrderData.liftDeliveryDate#' cfsqltype='CF_SQL_DATE'>
                          , <cfqueryparam value='#liftOrderData.liftReturnDate#' cfsqltype='CF_SQL_DATE'>
                          , <cfqueryparam value='#liftOrderData.liftConfirmationNumber#' cfsqltype='CF_SQL_VARCHAR'>
                          , <cfqueryparam value='#liftOrderData.liftNotes#' cfsqltype='CF_SQL_VARCHAR'>
                        ) 
          </cfquery>
        <cfelse>
          <cfquery name="local.saveLiftOrderData" result="local.saveLiftOrderDataResult" datasource="#arguments.datasourceName#">
            UPDATE  LiftOrders
            SET     liftId = <cfqueryparam value='#liftOrderData.liftId#' cfsqltype='CF_SQL_INTEGER'>
                    , deliveryDate = <cfqueryparam value='#liftOrderData.liftDeliveryDate#' cfsqltype='CF_SQL_DATE'>
                    , returnDate = <cfqueryparam value='#liftOrderData.liftReturnDate#' cfsqltype='CF_SQL_DATE'>
                    , confirmationNumber = <cfqueryparam value='#liftOrderData.liftConfirmationNumber#' cfsqltype='CF_SQL_VARCHAR'>
                    , notes = <cfqueryparam value='#liftOrderData.liftNotes#' cfsqltype='CF_SQL_VARCHAR'>
            WHERE   id = <cfqueryparam value='#liftOrderData.liftOrderId#' cfsqltype='CF_SQL_INTEGER'>
          </cfquery>
        </cfif>
        <cfif not local.saveLiftOrderDataResult.recordCount>
          <cfset liftOrderDetails.status  = false>
          <cfset liftOrderDetails.message = "Error on function 'saveLiftOrderDetails()': no records updated for the given lift order">
        </cfif>
        <cfcatch type="any">
          <cfset liftOrderDetails.status  = false>
          <cfset liftOrderDetails.message = "Error on function 'saveLiftOrderDetails()': #cfcatch.message#">
        </cfcatch>
      </cftry>
    </cfif>

    <cfreturn liftOrderSavingDetails />
  </cffunction>

  <cffunction name="validateLiftOrderData" access="public" returnType="struct" hint="I return a boolean to indicate whether the data is valid or not">
    <cfargument name="liftOrderData" type="struct" required="true" />
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfset isValidLiftOrderData = structNew()>
    <cfset isValidLiftOrderData.status = true>
    <cfset isValidLiftOrderData.error = arrayNew(1)>

    <!--- Check the given liftTypeId  --->
    <cfquery name="local.liftTypeId" datasource="#arguments.datasourceName#">
      SELECT id
      FROM LiftTypes
      WHERE id = <cfqueryparam value="#arguments.liftOrderData.liftTypeId#" cfsqltype="CF_SQL_INTEGER">
    </cfquery>
    <cfif not local.liftTypeId.recordCount>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'lift_type_id_hint'>
        <cfset errorDetails.message = 'Please select a "Lift Type" option'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
    </cfif>

    <!--- Check the given liftId  --->
    <cfquery name="local.liftId" datasource="#arguments.datasourceName#">
      SELECT id
      FROM Lifts
      WHERE id = <cfqueryparam value="#arguments.liftOrderData.liftId#" cfsqltype="CF_SQL_INTEGER">
    </cfquery>
    <cfif not local.liftId.recordCount>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'lift_id_hint'>
        <cfset errorDetails.message = 'Please select a "Lift Company" option'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
    </cfif>

    <!--- Check the given DeliveryDate  --->
    <cfif not isDate(arguments.liftOrderData.liftDeliveryDate)>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'delivery_date_hint'>
        <cfset errorDetails.message = 'Please select a "Delivery Date"'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
    </cfif>

    <!--- Check the given ReturnDate  --->
    <cfif not isDate(arguments.liftOrderData.liftReturnDate)>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'return_date_hint'>
        <cfset errorDetails.message = 'Please select a "Return Date"'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
    </cfif>

    <!--- Check the Return Date is not before the Delivery Date  --->
    <cfif isDate(arguments.liftOrderData.liftDeliveryDate) and isDate(arguments.liftOrderData.liftReturnDate)>
      <cfset dateComparison = dateCompare(arguments.liftOrderData.liftReturnDate, arguments.liftOrderData.liftDeliveryDate)>
      <cfif dateComparison eq -1>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'return_date_hint'>
        <cfset errorDetails.message = '"Return Date" is set before "Delivery Date"'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
      </cfif>
    </cfif>

    <!--- Check the given liftConfirmationNumber  --->
    <cfif not len(trim(arguments.liftOrderData.liftConfirmationNumber))>
        <cfset isValidLiftOrderData.status = false>
        <cfset errorDetails = structNew()>
        <cfset errorDetails.hintId = 'confirmation_number_hint'>
        <cfset errorDetails.message = 'Please enter a "Confirmation Number"'>
        <cfset arrayAppend(isValidLiftOrderData.error, errorDetails)>
    </cfif>

    <cfreturn isValidLiftOrderData>
  </cffunction>

  <cffunction name="deleteLiftOrderDetails" access="remote" returnType="struct" hint="I return a struct with the results of deleting a lift order">
    <cfargument name="liftOrderId" type="numeric" required="true" />
    <cfargument name="datasourceName" type="string" required="false" default="#this.datasourceName#" />

    <cfset var liftOrderDeletingDetails = structNew()>
    <cfset liftOrderDeletingDetails.status = true>
    <cfset liftOrderDeletingDetails.message = "Lift order deleted ok">
    <cfset liftOrderDeletingDetails.payload = structNew()>

    <cftry>
      <cfquery name="local.deleteLiftOrderData" result="local.deleteLiftOrderDataResult" datasource="#arguments.datasourceName#">
        DELETE FROM LiftOrders
        WHERE id = <cfqueryparam value="#arguments.liftOrderId#" cfsqltype="CF_SQL_INTEGER">
      </cfquery>
      <cfif not local.deleteLiftOrderDataResult.recordCount>
          <cfset liftOrderDeletingDetails.status  = false>
          <cfset liftOrderDeletingDetails.message = "Error on function 'deleteLiftOrderDetails()': no records updated for the given lift order">
      </cfif>
      <cfcatch type="any">
        <cfset liftOrderDeletingDetails.status  = false>
        <cfset liftOrderDeletingDetails.message = "Error on function 'deleteLiftOrderDetails()': #cfcatch.message#">
      </cfcatch>
    </cftry>

    <cfreturn liftOrderDeletingDetails />
  </cffunction>>
  
</cfcomponent>