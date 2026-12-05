# AGENTS.md
# Flutter E-Commerce Application — AI Agent Development Rules

> **Purpose:** This file is the central instruction manual for every AI coding agent working on this repository.
>
> **Project:** A feature-rich Flutter e-commerce mobile application with Customer and Admin roles.
>
> **Critical requirement:** Follow these rules throughout development. After the application has been implemented and verified, you MUST create a complete, beginner-friendly `README.md` in the repository root so the project owner can understand, install, run, test, use, and present the application.

---

## 1. Mission and project goals

Build a functional e-commerce mobile application using Flutter and Dart. The application should support a complete shopping journey, provide an administrative area, persist data, validate user input, handle errors gracefully, and include automated tests.

The project is also an academic Flutter project. Preserve the learning objectives expected from a Flutter course:

- Object-oriented programming with Dart.
- Asynchronous programming with `Future`, `async`, and `await`.
- Flutter widgets, forms, and validation.
- Multi-screen navigation.
- State management.
- Persistent local storage using SQLite and/or SharedPreferences.
- API integration where applicable.
- Clear separation between models, data/services, and UI/screens.
- CRUD, search, filtering, testing, and error handling.

### 1.1 User roles

**Customer**
- Browse and search products.
- Filter and sort products.
- View product details.
- Manage cart and wishlist.
- Manage delivery addresses.
- Apply eligible coupons.
- Place orders and select a payment method.
- Track orders and view order history.
- Review eligible purchased products.
- Manage profile and notifications.

**Admin**
- Access a protected administration area.
- View business dashboard and reports.
- Manage products, categories, brands, banners, and coupons.
- Manage customers and account status.
- Manage orders and order status transitions.
- Manage inventory and inventory transactions.
- Moderate reviews.
- View business statistics derived from application data.

Customer and Admin experiences may be implemented in one Flutter application, but access control, navigation, and UI responsibilities must be separated clearly.

### 1.2 Scope honesty

Do not claim that a simulated capability is a real external integration.

Examples:
- A simulated bank transfer is not a real bank integration.
- A local notification is not a push notification.
- A local SQLite application is not a multi-user cloud commerce platform.
- A mock API is not a production backend.

Document all assumptions and limitations in `README.md`.

---

## 2. Mandatory workflow before changing code

Before implementing or modifying any feature:

1. Inspect the repository structure.
2. Read `pubspec.yaml` and identify Flutter/Dart constraints.
3. Inspect existing source code, tests, assets, and configuration.
4. Identify the current architecture and state-management solution.
5. Identify existing completed, incomplete, and broken features.
6. Determine whether the project uses SQLite, an API, or another data source.
7. Reuse working code and existing conventions where reasonable.
8. Identify dependencies and compatibility risks.
9. Write a concise implementation plan for the requested task.
10. Identify the tests that will prove the change works.

Do not assume that a suggested folder or dependency already exists. Verify before using it.

Do not overwrite or delete existing work without a clear reason. Avoid broad rewrites when a targeted change is sufficient.

If important requirements are ambiguous, inspect the project first. Ask a concise clarification only when a decision cannot safely be made from the repository or existing requirements.

---

## 3. Technology and architecture decisions

### 3.1 Technology baseline

Use the versions and dependencies already established by the repository unless a change is necessary.

Preferred baseline:
- Flutter and Dart with null safety.
- Material 3.
- SQLite for persistent local data when the project is offline/local-first.
- SharedPreferences only for simple preferences and non-sensitive settings.
- A consistent state-management solution, such as Riverpod or Provider.
- GoRouter or Flutter Navigator, following the existing project.
- Repository Pattern to separate UI from data sources.
- Flutter's `flutter_test` for automated tests.

Do not add a package merely because it is popular. Before adding one:
- Explain why it is needed.
- Check compatibility with the project's Flutter/Dart versions.
- Prefer maintained packages.
- Avoid overlapping packages that solve the same problem.
- Update `pubspec.yaml` deliberately.

Do not migrate the whole project to a new state-management or navigation library without a strong reason.

### 3.2 Layer responsibilities

Use a clear separation of responsibilities.

**Presentation layer**
- Screens/pages.
- Reusable widgets.
- Forms and input validation presentation.
- UI state and user interaction.
- Navigation and visual feedback.

**Application/business-logic layer**
- Controllers, Notifiers, Providers, or equivalent.
- Use cases where they provide meaningful separation.
- Business rules and workflow orchestration.
- Authorization checks within the client application.
- Coordination between presentation and repositories.

**Data layer**
- Entities and data models.
- DTOs when needed.
- Repository implementations.
- Local and remote data sources.
- Database access and API clients.
- Serialization and data mapping.

Rules:
- Screens must not execute raw SQL.
- Widgets must not contain complex business workflows.
- Repositories must hide data-source details from presentation code.
- Business rules must be testable without rendering a screen.
- Avoid unnecessary abstraction and over-engineering.
- Keep dependencies flowing toward abstractions where practical.

### 3.3 Suggested feature-first structure

Adapt this structure to the actual repository; do not create empty folders or files without a purpose.

```text
lib/
├── main.dart
├── app/
│   ├── app.dart
│   ├── bootstrap.dart
│   └── router/
├── core/
│   ├── constants/
│   ├── config/
│   ├── database/
│   ├── errors/
│   ├── exceptions/
│   ├── network/
│   ├── storage/
│   ├── theme/
│   ├── utils/
│   ├── validators/
│   └── widgets/
├── features/
│   ├── auth/
│   ├── home/
│   ├── product/
│   ├── category/
│   ├── brand/
│   ├── search/
│   ├── cart/
│   ├── wishlist/
│   ├── address/
│   ├── coupon/
│   ├── checkout/
│   ├── payment/
│   ├── order/
│   ├── review/
│   ├── notification/
│   ├── profile/
│   └── admin/
└── shared/
    ├── models/
    ├── widgets/
    └── extensions/

test/
├── unit/
├── widget/
├── integration/
└── fixtures/

docs/
├── architecture/
├── database/
└── testing/
```

A feature may use a structure such as:

```text
features/product/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
└── presentation/
    ├── providers/
    ├── screens/
    └── widgets/
```

Use only the layers that add value. A small project does not need ceremonial classes for every operation.

---

## 4. Functional requirements

Implement features incrementally. A feature is not complete merely because its screen exists.

### 4.1 Authentication and authorization

Required:
- Registration.
- Login.
- Logout.
- Session persistence appropriate to the chosen architecture.
- Customer and Admin roles.
- Protected Admin navigation.
- Profile retrieval and editing.
- Password change if supported by the authentication design.
- Account active/blocked status.

Validation:
- Required fields cannot be empty.
- Email format must be valid.
- Duplicate email must be rejected.
- Password confirmation must match.
- Phone number must be validated according to the chosen rules.
- Errors must be shown clearly and near the relevant field.

Security:
- Never store plaintext passwords.
- Never hardcode production administrator credentials in source code.
- Do not treat hiding an Admin button as sufficient authorization.
- If a backend exists, enforce authorization on the server.
- If authentication is local-only, document that it is a learning/demo implementation, not production-grade authentication.

### 4.2 Home, banners, and product discovery

Home screen:
- Store identity and search entry point.
- Promotional banner carousel.
- Featured categories.
- New products.
- Best-selling products.
- Discounted products.
- Recommended or related products where supported.

Categories:
- Laptop.
- Phone.
- Tablet.
- Electronic accessories.
- Categories must be data-driven, not hardcoded into multiple unrelated screens.

Banners:
- Display multiple banners.
- Support navigation to a product or category when configured.
- Admin can create, edit, enable/disable, and delete banners when the data model supports it.

### 4.3 Product catalogue

Product list should show:
- Product image.
- Name.
- SKU or product code where useful.
- Current price.
- Original price when discounted.
- Discount indicator.
- Rating and review count when available.
- Stock/availability state.
- Wishlist action.
- Add-to-cart action.

Product detail should show:
- Product images.
- Name and SKU.
- Category and brand.
- Description/specifications.
- Current and original prices.
- Discount details.
- Available stock.
- Rating and reviews.
- Warranty information if modeled.
- Related products where supported.

Search:
- Search by product name and SKU.
- Search by category and brand when supported.
- Case-insensitive matching.
- Clear search action.
- Empty-results state.
- Search history only if it can be persisted and maintained correctly.

Filters:
- Category.
- Brand.
- Price range.
- In-stock status.
- Rating where supported.

Sorting:
- Price ascending.
- Price descending.
- Newest.
- Best-selling when sales data exists.
- Highest rated when rating data exists.

Filters should be combinable and resettable. Do not display filter options that are not backed by data.

### 4.4 Product administration

Admin can:
- List, create, view, update, and delete products.
- Search and filter products.
- Manage SKU, name, description, category, brand, price, discount, stock, status, and images.
- Enable or disable product visibility.

Validation:
- SKU must be unique.
- Name is required.
- Price must be greater than zero.
- Discounted price cannot exceed the original price.
- Stock cannot be negative.
- Referenced category and brand must exist.
- Deletion must respect references from order history and other records.

Prefer soft deletion or deactivation where historical records must remain understandable.

### 4.5 Shopping cart

Required:
- Add item.
- Increase/decrease quantity.
- Edit quantity.
- Remove item.
- Select/deselect individual items.
- Select/deselect all.
- Checkout selected items.
- Persist cart data.

Rules:
- Quantity must be at least one.
- Quantity cannot exceed available stock.
- Unavailable or disabled products must be handled clearly.
- Adding an existing product should update its cart quantity rather than create duplicate cart lines, unless product variants make separate lines necessary.
- Revalidate product price and stock during checkout.
- Do not calculate authoritative totals from text displayed by the UI.

### 4.6 Wishlist

Required:
- Add/remove a product.
- View wishlist.
- Move an item to cart.
- Avoid duplicate wishlist entries.
- Handle unavailable or deleted products gracefully.

### 4.7 Address management

Address fields:
- Recipient name.
- Phone number.
- Province/city.
- District.
- Ward.
- Detailed address.
- Delivery note.
- Default-address flag.

Rules:
- A customer can have at most one default address.
- Changing the default address must update the previous default.
- Preserve an address snapshot on an order.
- Do not silently change historical order delivery addresses when a customer edits their address book.

### 4.8 Coupons and promotions

Support, as applicable:
- Fixed-amount discount.
- Percentage discount.
- Maximum discount cap.
- Minimum order value.
- Start/end time.
- Usage limit.
- Per-user usage limit if modeled.
- Active/inactive status.

Validate coupon eligibility in business logic:
- Coupon exists.
- Coupon is active.
- Current time is within its validity window.
- Minimum order value is met.
- Usage limits have not been exceeded.
- Discount does not exceed the eligible amount.
- Coupon cannot be applied more than once contrary to its rules.

Admin can create, edit, deactivate, and inspect coupon usage.

### 4.9 Checkout

Checkout flow:
1. Select cart items.
2. Revalidate products, prices, and stock.
3. Select delivery address.
4. Select a supported shipping option.
5. Apply an eligible coupon.
6. Select payment method.
7. Review the price breakdown.
8. Confirm the order.
9. Create the order and order items.
10. Display the result and next steps.

Price breakdown:
- Subtotal.
- Discount.
- Shipping fee.
- Final total.

Critical rules:
- Reject an empty checkout.
- Recheck stock immediately before order creation.
- Prevent repeated taps from creating duplicate orders.
- Preserve product name, SKU, and unit-price snapshots in order items.
- Ensure order creation, stock changes, coupon usage, and cart updates are consistent.
- Use database transactions for multi-step local database operations.
- If a backend exists, authoritative order creation and pricing must happen on the server.

### 4.10 Payment

Possible methods:
- Cash on Delivery (COD).
- Simulated bank transfer.
- Simulated online payment.

Possible payment states:
- PENDING.
- SUCCESS.
- FAILED.
- REFUNDED.

Rules:
- Make simulated payment unmistakably clear in the UI and documentation.
- Do not claim that a mock payment transfers real money.
- Prevent duplicate payment records for the same payment attempt.
- Keep payment status distinct from order status.
- Record reference and timestamps when available.
- COD must have an appropriate payment lifecycle.

### 4.11 Orders

Order information:
- Unique order code.
- Customer reference.
- Order item snapshots.
- Delivery address snapshot.
- Subtotal, discount, shipping fee, total.
- Payment method and payment status.
- Order status.
- Created/updated timestamps.
- Status history.

Suggested statuses:
- PENDING.
- CONFIRMED.
- PROCESSING.
- SHIPPING.
- DELIVERED.
- COMPLETED.
- CANCELLED.
- REFUNDED.

Define allowed transitions explicitly. A normal flow may be:

`PENDING → CONFIRMED → PROCESSING → SHIPPING → DELIVERED → COMPLETED`

Cancellation and refund paths must be defined separately.

Customer:
- View order history.
- Search/filter by order code or status.
- View order details.
- Track status history.
- Cancel only when policy permits.
- Confirm receipt if that step is part of the workflow.

Admin:
- View and search orders.
- Filter by status and date.
- View order details.
- Update status only through valid transitions.
- Cancel or process refunds only under defined rules.

Inventory rules:
- Decrement stock exactly once when the order is committed, according to the chosen inventory policy.
- Restore stock exactly once when a qualifying cancellation occurs.
- Do not restore stock twice.
- Record inventory changes for auditability.
- Never derive historical order totals from current product prices.

### 4.12 Reviews and ratings

Required:
- Rating from 1 to 5.
- Written comment.
- Display review list.
- Calculate average rating and count from persisted reviews.
- Admin moderation where supported.

Rules:
- Only eligible purchasers may review if verified-purchase reviews are part of the design.
- Prevent duplicate reviews according to the chosen policy.
- Validate rating range.
- Do not fabricate ratings or review counts.

### 4.13 Notifications

Support in-app notifications for:
- Order created.
- Order confirmed.
- Order shipped.
- Order delivered/completed.
- Order cancelled.
- Relevant promotions.

If push notifications are not integrated, implement local/in-app notifications only and document the limitation.

### 4.14 Customer profile

Provide:
- Profile viewing and editing.
- Address management entry point.
- Order history entry point.
- Wishlist entry point.
- Notification entry point.
- Password change if supported.
- Logout.

### 4.15 Admin dashboard and reports

Dashboard metrics must be calculated from actual persisted data:
- Revenue.
- Order count.
- Customer count.
- Product count.
- Pending orders.
- Orders by status.
- Low-stock products.
- Best-selling products when order data supports the calculation.

Date filters may include:
- Today.
- Last 7 days.
- Current month.
- Current year.
- Custom date range if practical.

Charts must reflect real query results. Never display hardcoded demo numbers as live business statistics.

### 4.16 Admin management modules

Provide, where applicable:
- Product management.
- Category management.
- Brand management.
- Customer management.
- Order management.
- Inventory management.
- Coupon management.
- Banner management.
- Review moderation.
- Reports.

Customer management may include viewing details, order history, and blocking/unblocking accounts. Protect administrator access and do not allow the last required administrator to be accidentally disabled.

Inventory management should record:
- Product.
- Quantity change.
- Transaction type.
- Reason.
- Timestamp.
- Admin/user responsible when available.

---

## 5. Data model and database rules

Design the schema based on actual feature requirements. Potential entities include:

- User
- Role
- Product
- Category
- Brand
- ProductImage
- Cart
- CartItem
- WishlistItem
- Address
- Coupon
- CouponUsage
- Order
- OrderItem
- Payment
- Review
- Notification
- InventoryTransaction
- Banner
- OrderStatusHistory

Not every entity must be a separate table if the chosen design has a justified alternative.

### 5.1 Data integrity

- Define primary keys and foreign keys.
- Define relationships and delete behavior.
- Prevent duplicate records where uniqueness is required.
- Add indexes for common search/filter fields where useful.
- Use consistent timestamp handling.
- Use database constraints where appropriate.
- Use transactions for multi-step operations.
- Preserve historical order and payment information.
- Handle nullability intentionally.
- Keep migrations/versioning when using SQLite.

### 5.2 Money and calculations

- Use a consistent currency representation.
- Avoid floating-point rounding errors for authoritative monetary calculations.
- Define rounding rules for percentage discounts.
- Ensure subtotal, discount, shipping, and total are calculated consistently.
- Recalculate authoritative totals in business logic or server logic, not from UI labels.

### 5.3 Seed data

Provide realistic seed data for demonstration when useful:
- Admin/demo account, only through a documented safe setup mechanism.
- Customer accounts.
- Categories and brands.
- Products with varied prices and stock.
- Banners.
- Coupons.
- Sample orders and reviews where needed.

Clearly label demo credentials and seed data as development/demo data. Never ship a hardcoded production password.

---

## 6. UI/UX and accessibility

Use a consistent, modern, clean shopping experience.

Design principles:
- Clear hierarchy.
- Consistent spacing and typography.
- Readable contrast.
- Predictable navigation.
- Reusable components.
- Appropriate loading, empty, error, and success states.
- Avoid unnecessary visual effects and excessive decoration.
- Avoid a generic collection of disconnected screens.

Create a shared design system using ThemeData and reusable tokens for:
- Colors.
- Typography.
- Spacing.
- Radius.
- Elevation.
- Buttons.
- Inputs.
- Cards.
- Icons.
- Feedback components.

Responsive requirements:
- Support small and large phones.
- Support tablet layouts where practical.
- Prevent RenderFlex/viewport overflow.
- Ensure forms remain usable when the keyboard is visible.
- Keep tap targets comfortably usable.
- Handle long product names and prices without layout breakage.

Accessibility:
- Use meaningful labels and semantics for important controls.
- Do not communicate status by color alone.
- Maintain readable text contrast.
- Support text scaling where practical.
- Provide useful validation and error messages.

Every important screen should handle:
- Initial/loading state.
- Success/content state.
- Empty state.
- Error state.
- Disabled or unavailable actions.

Destructive actions such as deleting products or cancelling orders require confirmation where appropriate.

---

## 7. State management and navigation

Use one consistent state-management approach throughout the application.

Requirements:
- Keep business logic out of widgets.
- Avoid unnecessary rebuilds.
- Represent loading, success, empty, and error states explicitly.
- Dispose controllers and resources.
- Avoid state updates after widget disposal.
- Avoid duplicate network/database requests where practical.
- Keep navigation definitions centralized or consistently organized.
- Protect Admin routes.
- Handle unauthenticated and unauthorized navigation.
- Preserve intended navigation behavior after login/logout.

Do not mix multiple state-management libraries without a documented reason.

---

## 8. Error handling and resilience

Create consistent error handling.

Handle:
- Validation failures.
- Database failures.
- Missing records.
- Duplicate records.
- Insufficient stock.
- Invalid order transitions.
- Invalid or expired coupons.
- Payment failure.
- Network errors if APIs exist.
- Timeouts if APIs exist.
- Unexpected null or malformed data.
- Permission failures.

Rules:
- Show understandable messages to users.
- Keep technical details in appropriate debug logs, not user-facing messages.
- Do not silently swallow exceptions.
- Do not expose secrets or sensitive personal data in logs.
- Ensure loading indicators are dismissed after success or failure.
- Prevent a failed operation from leaving partially updated state.

---

## 9. Security and privacy

- Never store plaintext passwords.
- Do not hardcode production secrets or credentials.
- Do not log passwords, tokens, or sensitive personal information.
- Validate all user input.
- Enforce role permissions.
- Prevent Customer from changing product prices, payment outcomes, or order statuses.
- Prevent unauthorized access to Admin features.
- Do not trust client-provided totals, discounts, or stock values when a backend exists.
- Use HTTPS for remote services.
- Store only necessary personal data.
- Document limitations of local-only authentication and storage.

For a local-only academic implementation, explain that client-side role checks and local data are not equivalent to server-enforced production security.

---

## 10. Testing strategy — mandatory

Testing is part of implementation, not an optional final activity.

### 10.1 Test categories

**Unit tests**
- Models and serialization.
- Validators.
- Price calculations.
- Coupon rules.
- Cart logic.
- Product filtering and sorting.
- Repository behavior.
- Authentication logic.
- Order state transitions.
- Inventory adjustments.
- Payment state handling.
- Review calculations.

**Widget tests**
- Login and registration forms.
- Home screen.
- Product list and detail.
- Search/filter controls.
- Cart.
- Checkout.
- Order history/detail.
- Profile.
- Admin dashboard.
- Admin CRUD screens.
- Loading, empty, error, and success states.
- Confirmation dialogs.
- Important navigation behavior.

**Integration tests**
- Register/login/logout.
- Browse/search/filter products.
- Add/update/remove cart items.
- Persist cart across app restart when supported.
- Apply coupon and checkout.
- Create an order and update inventory.
- Admin order processing.
- Customer order tracking.
- Admin CRUD workflows.
- Role-protected navigation.

**Negative tests**
- Empty form submission.
- Invalid email/phone.
- Incorrect password.
- Duplicate email/SKU.
- Negative or zero price.
- Negative quantity.
- Quantity exceeding stock.
- Out-of-stock checkout.
- Expired coupon.
- Coupon below minimum spend.
- Invalid order transition.
- Repeated checkout submission.
- Duplicate payment attempt.
- Missing database record.
- Database failure.
- API timeout/network failure if applicable.
- Unauthorized Admin access.

### 10.2 Suggested test structure

Adapt to the actual codebase:

```text
test/
├── unit/
│   ├── models/
│   ├── validators/
│   ├── repositories/
│   ├── services/
│   └── business_logic/
├── widget/
│   ├── auth/
│   ├── product/
│   ├── cart/
│   ├── checkout/
│   ├── order/
│   └── admin/
├── integration/
│   ├── auth_flow_test.dart
│   ├── shopping_flow_test.dart
│   ├── checkout_flow_test.dart
│   ├── order_flow_test.dart
│   └── admin_flow_test.dart
└── fixtures/
```

### 10.3 Test quality rules

- Tests must verify behavior, not merely execute lines.
- Cover success and failure cases.
- Use deterministic fixtures.
- Use fakes/mocks at appropriate boundaries.
- Tests must not depend on execution order.
- Avoid arbitrary delays.
- Control time for coupon expiry and date-dependent behavior.
- Test monetary and inventory edge cases carefully.
- Add a regression test when fixing a reproducible bug.
- Do not weaken or delete a test merely to make the suite pass.
- Do not claim tests passed unless they were actually run.

### 10.4 Required verification commands

Run the commands supported by the repository:

```bash
flutter pub get
dart format --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
```

Run integration tests with the appropriate device/emulator command and document any environment prerequisites.

After each meaningful feature:
1. Format changed code.
2. Run analyzer.
3. Run relevant tests.
4. Run broader tests when shared behavior is affected.
5. Fix regressions before proceeding.

Do not report success when a command was not run. Report blocked tests and the reason honestly.

---

## 11. Coding conventions

Follow existing project conventions where they are consistent. Otherwise use:

- Files: `snake_case.dart`.
- Classes/enums: `PascalCase`.
- Variables/functions: `lowerCamelCase`.
- Constants: consistent Dart naming convention.
- Prefer explicit types where they improve clarity.
- Use null safety correctly.
- Avoid unnecessary `dynamic`.
- Keep functions focused.
- Extract reusable widgets when they improve clarity.
- Avoid duplicated business rules.
- Avoid giant screen files.
- Dispose controllers, focus nodes, and streams.
- Do not leave debug prints in production code.
- Use structured logging if needed.
- Comment non-obvious business rules and complex decisions.
- Do not add comments that merely repeat the code.
- Keep dependencies and imports organized.
- Do not leave TODOs for functionality claimed as complete.

---

## 12. Development phases and acceptance criteria

Work incrementally. Do not attempt to generate the entire application in one uncontrolled change.

### Phase 1 — Foundation
- Inspect project.
- Confirm technology decisions.
- Establish architecture, theme, navigation, storage/database, error handling, and test setup.

Acceptance:
- App launches.
- Architecture is documented.
- A basic test runs.
- No new analyzer errors.

### Phase 2 — Authentication
- Registration.
- Login.
- Logout.
- Session handling.
- Role-aware navigation.

Acceptance:
- Valid and invalid authentication paths work.
- Customer/Admin access is separated.
- Tests cover the main rules.

### Phase 3 — Product discovery
- Home.
- Banners.
- Categories.
- Product list/detail.
- Search/filter/sort.

Acceptance:
- Product data comes from the repository.
- Search and filters work together.
- Loading/empty/error states exist.
- Relevant tests pass.

### Phase 4 — Shopping features
- Cart.
- Wishlist.
- Address book.
- Coupons.

Acceptance:
- Cart is persisted.
- Quantity and coupon rules are validated.
- Calculations are tested.

### Phase 5 — Checkout and orders
- Checkout.
- Payment method flow.
- Order creation.
- Order history and tracking.
- Inventory consistency.

Acceptance:
- Complete order flow works.
- Duplicate submissions are prevented.
- Stock and order data remain consistent.
- Critical integration tests pass.

### Phase 6 — Customer account
- Profile.
- Reviews.
- Notifications.

Acceptance:
- Customer can manage supported account features.
- Eligibility and validation rules are tested.

### Phase 7 — Admin
- Dashboard.
- Product/category/brand management.
- Customer management.
- Order management.
- Inventory.
- Coupons/banners.
- Review moderation.
- Reports.

Acceptance:
- Admin CRUD operations work.
- Admin-only routes are protected.
- Dashboard figures come from stored data.
- Relevant tests pass.

### Phase 8 — Quality and release readiness
- Run all tests.
- Resolve analyzer issues.
- Review responsive layouts.
- Verify persistence.
- Review security limitations.
- Test on emulator or physical device where available.

Acceptance:
- Main user journeys are verified.
- Known limitations are documented.
- Test results are recorded honestly.

### Phase 9 — Documentation (mandatory)
After the implemented application has been verified, create or update the root `README.md` as specified in Section 13.

Do not consider the project handoff complete until the README is useful, accurate, and consistent with the actual implementation.

---

## 13. Mandatory README.md deliverable

**This requirement is mandatory. After implementation and verification, the AI Agent MUST generate `README.md` in the repository root.**

The README is intended for the project owner, who needs to understand the application and may be learning Flutter. Write it in clear, natural Vietnamese. Keep technical names, commands, class names, and package names in their original form.

Do not create a README that merely says the project is an e-commerce app. Explain the actual project.

### 13.1 Required README sections

The README must include:

1. **Project title**
   - Application name.
   - Short description.
   - Project purpose and academic context if relevant.

2. **Project overview**
   - What the application does.
   - Who uses it.
   - Customer and Admin capabilities.
   - What is implemented versus simulated.

3. **Feature list**
   - Group features by module.
   - Mark completed, partial, planned, or unavailable accurately.
   - Explain important workflows.

4. **Technology stack**
   - Flutter version if known.
   - Dart version if known.
   - Packages actually used.
   - State management.
   - Navigation.
   - Database/storage.
   - API/backend if present.
   - Testing tools.

5. **Architecture**
   - Explain the architecture in beginner-friendly Vietnamese.
   - Explain the responsibility of each major folder.
   - Include a Mermaid architecture diagram if it improves understanding.
   - Explain the data flow from Screen to State/Controller to Repository to Data Source.
   - Explain why the project is organized this way.

6. **Project structure**
   - Show the actual important folder/file tree.
   - Explain important directories and entry-point files.
   - Do not document folders that do not exist.

7. **Database design**
   - Identify actual tables/entities.
   - Explain important fields and relationships.
   - Include an ER diagram in Mermaid if practical.
   - Explain how database initialization and migrations work.
   - Explain seed/demo data setup.
   - Never invent a schema that differs from the implementation.

8. **Installation prerequisites**
   - Required Flutter/Dart versions.
   - Android Studio/Android SDK or other required tools.
   - Emulator or physical device requirements.
   - Any backend/database prerequisites.

9. **Installation and setup**
   - Clone/open project instructions where repository URL is known.
   - `flutter pub get`.
   - Environment/configuration setup.
   - Database setup.
   - Asset setup if necessary.
   - Explain required configuration files without exposing secrets.

10. **How to run**
    - Exact commands that work for the project.
    - How to select a device.
    - How to run in debug mode.
    - How to build an APK if supported.
    - Troubleshooting for common setup problems.

11. **Demo accounts**
    - List only accounts actually created by the seed/demo setup.
    - Clearly label demo credentials.
    - Explain how they are initialized.
    - Never invent credentials.
    - Never include production secrets.

12. **User guide**
    - How to register/login.
    - How to browse/search/filter products.
    - How to use wishlist and cart.
    - How to checkout.
    - How to view and track orders.
    - How to use supported profile features.

13. **Admin guide**
    - How to access Admin.
    - Dashboard overview.
    - Product/category/brand management.
    - Order processing.
    - Inventory management.
    - Coupon/banner management.
    - Reports and review moderation.

14. **Business rules**
    - Price calculation.
    - Coupon calculation.
    - Stock handling.
    - Order status transitions.
    - Cancellation/refund behavior.
    - Payment simulation limitations.

15. **Testing guide**
    - Unit, Widget, and Integration Test explanations.
    - How to run all tests.
    - How to run a specific test file.
    - Coverage command if configured.
    - Summary of test scenarios.
    - Actual test execution status and known failures.

16. **Troubleshooting**
    - Dependency resolution.
    - Flutter SDK issues.
    - Emulator/device issues.
    - Database initialization/migration issues.
    - Asset loading.
    - Common runtime errors.
    - Backend/network problems if applicable.

17. **Limitations and future improvements**
    - Features not implemented.
    - Simulated integrations.
    - Security limitations.
    - Suggested future enhancements.
    - Clearly distinguish planned work from completed work.

18. **Development workflow**
    - How to add a feature.
    - Where to put models, repositories, state, screens, and widgets.
    - How to add/update tests.
    - How to update documentation.

19. **Project status**
    - Completed modules.
    - Partially completed modules.
    - Known bugs.
    - Last verified commands/results.
    - Date of documentation update if known.

### 13.2 README accuracy rules

- Generate README from the actual source code and configuration, not from assumptions in this AGENTS file.
- Verify every command before documenting it when possible.
- Use the actual package names and actual folder structure.
- Do not claim an external integration exists unless it is implemented and configured.
- Do not claim a test passed unless it was run successfully.
- Do not invent demo accounts, API URLs, environment variables, or database tables.
- Use placeholders for secrets and explain how the owner should configure them.
- If something cannot be verified, label it clearly as “Chưa xác minh” or “Cần cấu hình”.
- Keep README updated when significant features, commands, architecture, schema, or setup steps change.

### 13.3 README as a handoff document

A beginner should be able to read `README.md` and answer:
- What is this application?
- What can Customer do?
- What can Admin do?
- Which technologies are used?
- How is the source code organized?
- Where is the database?
- How do I install and run it?
- How do I log in with demo accounts?
- How do I test it?
- How does an order move from cart to completion?
- What is simulated and what is real?
- What remains unfinished?

If the README cannot answer these questions, improve it before declaring documentation complete.

---

## 14. Definition of Done

A feature may be marked **COMPLETED** only when all applicable criteria are satisfied:

- [ ] UI is implemented and usable.
- [ ] Business logic is implemented.
- [ ] Data model is correct.
- [ ] Repository/data source is connected.
- [ ] Data persistence works where required.
- [ ] Input validation is implemented.
- [ ] Loading state is handled.
- [ ] Empty state is handled where applicable.
- [ ] Error state is handled.
- [ ] Success feedback is provided.
- [ ] Authorization is enforced where applicable.
- [ ] Unit tests exist for important business rules.
- [ ] Widget tests exist for important UI behavior.
- [ ] Integration tests exist for critical workflows.
- [ ] Formatting and analyzer checks have been run.
- [ ] No known regression has been introduced.
- [ ] Documentation is updated where needed.

The **project handoff** is complete only when:
- [ ] Main Customer journeys have been verified.
- [ ] Main Admin journeys have been verified.
- [ ] Persistence and data integrity have been checked.
- [ ] Tests have been run and results reported honestly.
- [ ] Known limitations are documented.
- [ ] Root `README.md` has been generated and reviewed.
- [ ] Setup and run instructions match the actual project.

---

## 15. Required AI Agent response format

At the end of each implementation task, report:

### Work completed
- What was implemented or changed.
- Important files created/modified.
- Business rules affected.

### Verification
- Commands actually executed.
- Test results.
- Analyzer/formatting results.
- Device/emulator verification, if performed.

### Remaining work
- Incomplete requirements.
- Known bugs.
- Blockers and assumptions.

### Documentation
- Whether `README.md` or other documentation was updated.
- What changed in the documentation.

Never claim completion based only on code generation. Verification must be based on actual execution or clearly marked as not performed.

---

## 16. Final instruction to the AI Agent

Treat this `AGENTS.md` as the central source of development rules.

Work carefully, incrementally, and transparently. Understand the existing repository before making changes. Build complete, testable business features rather than disconnected UI screens. Preserve data integrity, protect role-based functionality, and document simulated or unavailable integrations honestly.

**Most importantly: once the application implementation is complete and verified, generate a detailed Vietnamese `README.md` in the project root. The README must explain the actual application, architecture, source structure, database, features, installation, execution, demo usage, testing, limitations, and development workflow so the project owner can understand and maintain the project.**

Do not mark the project handoff complete until this README exists and has been checked against the real implementation.
