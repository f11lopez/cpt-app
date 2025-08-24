## Create the Lift Orders System

### Before you jump in

The instructions here, and how closely you follow them, are part of the process. If you don't follow all of the instructions here, it's less likely that you will be a good fit for our team.

If you do not understand any of the instructions here about the use of Git, such as opening a draft PR, we suggest you Google those things, we're not asking for anything unusual here.

### Background

At CPT we need to rent lifts in order to complete our work at retail stores. We rent lifts of all different types from a number of rental companies. We need to keep track of those lifts. That's where you come in.

In this code challenge we are giving you a 'green field' opportunity to re-write our lift order functionality. We've removed all the dead and buggy code we currently have in Production, you have a clean slate to work from.

### Deliverables

You'll submit a **Pull Request** as your deliverable for this exercise. That pull request will be reviewed by the team here for completeness.

You can commit along the way, but only open the (reviewable) pull request when you are done, once we get it we will jump in and review. Iron out any bugs before we do that, please.

---

### Estimate

Once you've reviewed the requirements and shaped up the size of the challenge, open a **draft Pull Request**. The **first comment on the draft PR** must include your estimate of how long you expect the work to take.

Please ignore the Pull Request that Github Classroom opens. Make your own branch `submission` and push that as the draft PR.

---

### Scope

- The functionality that the submission should cover is **the ability to add, edit, or delete a lift order, and list the lift orders in the system** (we started you off with some lift orders in the database).
- We have included a Microsoft SQL Server container with the required tables, and sample data for this exercise. No part of this task includes any updates to the structure of the database. Your work will only be updating records in the `LiftOrders` table.<br/><br/>
<div align="center">
  <img width="1028" height="634" alt="Database ERD" src="./readme_images/20250723_RT_ERD.png" />
  <p>Database ERD</p>
</div>
<br/><br/>

- You have to build the views to add, list, edit and delete the lift orders. How you approach that is up to you, but see the important note on frameworks below.
- ARIA and ADA accessibility requirements are out of scope.
- Basic styling via CSS is expected.
- **We're not judging you on design skills**, but the final output should be legible, user-friendly, and reasonably well-structured. It should feel like a usable web page, not just raw html elements thrown together.
- The only particular call out we are making as a UX/UI requirement is the form.<br/><br/>
<div align="center">
  <img width="750" height="960" alt="Screenshot of Lift Orders form" src="./readme_images/20250723_RT_Form.png" />
  <p>A mock up of the Lift Orders form</p>
</div>
<br/><br/>

- It must have the fields as shown in the screenshot, and the Lift Company select must show the company name and rate for the type of lift previously selected. This is achievable based on the existing relationships in the database.
- You are responsible for fetching the available lifts, their cost, and the rental company to populate the Lift Company following a selection of the lift type.
- Also note the estimated cost is based off the price multiplied by the number of days of rental (assume each date counts as a full day, so an order delivered on July 25th and returned on July 26th counts as two days), it is not stored in the database, nor is editable on the form.<br/><br/>
<div align="center">
  <img width="694" height="362" alt="Screenshot of lift orders 'Lift Company' select showing options" src="./readme_images/20250723_RT_Lift_Company.png" />
  <p>The Lift Company select options</p>
</div>
<br/><br/>

- Please also see the index screenshot for some idea of how we'd like to see the listing of the lift orders.<br/><br/>
<div align="center">
  <img width="1881" height="725" alt="Screenshot of a typical Lift Orders index page with a table of lift orders" src="./readme_images/20250723_RT_Index.png" />
  <p>A mock up of the list orders listing view (index)</p>
</div>

Your code must include:

- Modern HTML5 markup.
- Up-to-date ColdFusion best practices.
- Web best practices.
- **Vanilla JavaScript only** (No jQuery, no Bootstrap, no React, no Vue, etc.).
- Table-based layouts only where appropriate.
- Strong form validation and user experience (HTML5 validation alone is insufficient)
  - No bad data should be accepted.
  - Errors should be clearly communicated to users.
  - Errors should be displayed next to their corresponding fields.
- **Server-side validation is required**

**NOTE** We consider the [MDN Docs](https://developer.mozilla.org/en-US/docs/Web) as the defacto standard when it comes to best practices for web applications. If in doubt, follow their advice.

We also have a mantra of **clear over clever**. Write code you'll understand six months from now if you need to return to it.

---

### Style Guidelines

We follow a loose internal style guide. For this exercise, please stick to the following conventions:

- **HTML**

  - IDs: all lowercased with underscores (snake_case) (e.g., `user_form`).
  - Classes: all lowercased with hyphens (kebab-case) (e.g., `form-container`).
  - Use IDs or data attributes for JavaScript hooks.
  - Use classes only for styling.
  - Prefer `data-` attributes for other metadata.

- **JavaScript**

  - Keep in its own file where possible.
  - Use `camelCase` for variables and functions, `PascalCase` for classes.
  - Use [Prettier's playground](https://prettier.io/playground/) to format your JavaScript.

- **Frameworks**
  - We don't have any ColdFusion framework included in the Docker file. Please do not add one.
  - We don't use JavaScript frameworks, please do not add one.
  - We appreciate they are a good way to avoid boilerplate and handle certain common scenarios, but for this exercise we want to see you work without them.

---

### Suggestions

If anything here feels confusing, call it out in your PR or comments. We're looking for thoughtful and curious developers.

Good luck!
