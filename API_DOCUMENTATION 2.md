# VMS Backend API

This reference is derived from the Express route registrations in `Server/app.js` and the route modules under `Server/routes`. Keep it synchronized with those files when endpoints change.

## Base URL and conventions

- API prefix: `http://<host>:<port>/api/v1` (`port` is set by the server configuration).
- Health check: `GET http://<host>:<port>/health`.
- Authenticated requests use `Authorization: Bearer <accessToken>`.
- JSON request bodies use `Content-Type: application/json`, except file uploads, which use `multipart/form-data`.
- Path parameters written as `:id`, `:tripId`, etc. are supplied as URL segments.

Successful responses use the common envelope:

```json
{
  "status": "success",
  "comment": "success",
  "data": {},
  "errCode": null,
  "sucCode": 200
}
```

Error responses use `status: "failed"`, `data: null`, `errCode` set to the HTTP status, and `sucCode: null`. Authentication failures return `401`; role failures return `403`; unknown routes return `404`.

Example health response:

```json
{
  "status": "success",
  "comment": "success",
  "data": {
    "service": "vms-backend",
    "status": "healthy"
  },
  "errCode": null,
  "sucCode": 200
}
```

## Health

| Method | Path | Access | Purpose |
|---|---|---|---|
| GET | `/health` | Public | Health/status check |

## Authentication

Source: [Server/routes/auth/auth/auth.routes.js](./Server/routes/auth/auth/auth.routes.js)

| Method | Path | Access | Purpose |
|---|---|---|---|
| POST | `/api/v1/auth/login` | Public | Sign in (`username`, `password`) |
| POST | `/api/v1/auth/refresh` | Public | Refresh tokens (`refreshToken`) |
| GET | `/api/v1/auth/me` | Bearer token | Get the authenticated user |

## Admin

These endpoints require a bearer token and the `ADMIN` or `OPERATIONS` role.

### Vehicles

Source: [Server/routes/admin/vehicle/vehicle.routes.js](./Server/routes/admin/vehicle/vehicle.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/admin/vehicles` | List vehicles |
| GET | `/api/v1/admin/vehicles/:id` | Get a vehicle |
| POST | `/api/v1/admin/vehicles` | Create a vehicle |
| PUT | `/api/v1/admin/vehicles/:id` | Update a vehicle |
| DELETE | `/api/v1/admin/vehicles/:id` | Delete a vehicle |
| GET | `/api/v1/admin/vehicles/expiring-documents` | List vehicles with expiring documents |
| POST | `/api/v1/admin/vehicles/:id/documents` | Add a vehicle document |

### Drivers and assistants

Source: [Server/routes/admin/crew/crew.routes.js](./Server/routes/admin/crew/crew.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/admin/drivers` | List drivers |
| GET | `/api/v1/admin/drivers/:id` | Get a driver |
| POST | `/api/v1/admin/drivers` | Create a driver |
| PUT | `/api/v1/admin/drivers/:id` | Update a driver |
| DELETE | `/api/v1/admin/drivers/:id` | Delete a driver |
| GET | `/api/v1/admin/drivers/expiring-licences` | List drivers with expiring licences |
| GET | `/api/v1/admin/assistants` | List assistants |
| GET | `/api/v1/admin/assistants/:id` | Get an assistant |
| POST | `/api/v1/admin/assistants` | Create an assistant |
| PUT | `/api/v1/admin/assistants/:id` | Update an assistant |
| DELETE | `/api/v1/admin/assistants/:id` | Delete an assistant |

### Maintenance

Source: [Server/routes/admin/maintenance/maintenance.routes.js](./Server/routes/admin/maintenance/maintenance.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/admin/maintenance-types` | List maintenance types |
| POST | `/api/v1/admin/maintenance-types` | Create a maintenance type |
| PUT | `/api/v1/admin/maintenance-types/:id` | Update a maintenance type |
| DELETE | `/api/v1/admin/maintenance-types/:id` | Delete a maintenance type |
| GET | `/api/v1/admin/maintenance` | List maintenance records |
| POST | `/api/v1/admin/maintenance` | Create a maintenance record |

## Operations

Unless stated otherwise, these endpoints require a bearer token and the `ADMIN` or `OPERATIONS` role.

### Trips

Source: [Server/routes/operations/trip/trip.routes.js](./Server/routes/operations/trip/trip.routes.js)

The trip routes are mounted at **both** `/api/v1/operations` and `/api/v1/admin`; each endpoint below is available with either prefix.

| Method | Route suffix | Purpose |
|---|---|---|
| GET | `/trips` | List trips |
| GET | `/trips/:id` | Get a trip |
| POST | `/trips` | Create a trip |
| PUT | `/trips/:id` | Update a trip |
| DELETE | `/trips/:id` | Delete a trip |
| POST | `/trips/:id/cancel` | Cancel a trip |
| GET | `/trips/:id/available-vehicles` | Find vehicles available for a trip |
| POST | `/trips/:id/assign` | Assign trip resources |
| POST | `/trips/:id/replace-crew` | Replace trip crew |

For example, `GET /trips` is available at `/api/v1/operations/trips` and `/api/v1/admin/trips`.

### Inquiries

Source: [Server/routes/operations/inquiry/inquiry.routes.js](./Server/routes/operations/inquiry/inquiry.routes.js)

| Method | Path | Purpose |
|---|---|---|
| POST | `/api/v1/operations/inquiries/upload` | Upload an inquiry PDF (`inquiryPdf`, max 15 MB) |
| GET | `/api/v1/operations/inquiries/:id` | Get an inquiry |

### Bookings

Source: [Server/routes/operations/booking/booking.routes.js](./Server/routes/operations/booking/booking.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/operations/bookings` | List bookings |
| GET | `/api/v1/operations/bookings/:id` | Get a booking |
| POST | `/api/v1/operations/bookings` | Create a booking |
| PUT | `/api/v1/operations/bookings/:id` | Update a booking |
| POST | `/api/v1/operations/bookings/:id/cancel` | Cancel a booking |
| DELETE | `/api/v1/operations/bookings/:id` | Delete a booking |

### Running chart

Source: [Server/routes/operations/schedule/running-chart.routes.js](./Server/routes/operations/schedule/running-chart.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/operations/running-chart` | Get running chart |
| GET | `/api/v1/operations/running-chart/matrix` | Get running chart matrix |

Both endpoints accept optional `month`, `year`, and `seatCategory` query parameters.

### Expense review and reimbursements

Sources: [Server/routes/operations/expense/expense-review.routes.js](./Server/routes/operations/expense/expense-review.routes.js), [Server/routes/operations/reimbursement/reimbursement.routes.js](./Server/routes/operations/reimbursement/reimbursement.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/operations/trips/:id/expenses` | List expenses for a trip |
| PATCH | `/api/v1/operations/expenses/:id/review` | Review an expense |
| GET | `/api/v1/operations/reimbursements` | List reimbursements |
| POST | `/api/v1/operations/trips/:id/reimbursements` | Create a trip reimbursement |
| GET | `/api/v1/operations/trips/:id/reimbursements` | List reimbursements for a trip |

Expense review requires `status` to be `APPROVED`, `ADJUSTED`, or `REJECTED`; `approved_amount` and `reviewer_comment` are optional.

### Payments

Source: [Server/routes/operations/payment/payment.routes.js](./Server/routes/operations/payment/payment.routes.js)

All payment paths below are prefixed with `/api/v1/operations/payments`.

| Method | Route suffix | Purpose |
|---|---|---|
| GET | `/context/trips` | Get trip payment context |
| GET | `/trips-context` | Get trip payment context (alias) |
| GET | `/customer` | List customer payments |
| GET | `/customer/:id` | Get a customer payment |
| POST | `/customer` | Create a customer payment |
| PUT | `/customer/:id` | Update a customer payment |
| DELETE | `/customer/:id` | Delete a customer payment |
| GET | `/crew-settlements` | List crew payment settlements |
| GET | `/crew-settlement` | List crew payment settlements (alias) |
| GET | `/crew-settlements/:id` | Get a crew payment settlement |
| GET | `/crew-settlement/:id` | Get a crew payment settlement (alias) |
| POST | `/crew-settlements` | Create a crew payment settlement |
| POST | `/crew-settlement` | Create a crew payment settlement (alias) |
| PUT | `/crew-settlements/:id` | Update a crew payment settlement |
| PUT | `/crew-settlement/:id` | Update a crew payment settlement (alias) |
| DELETE | `/crew-settlements/:id` | Delete a crew payment settlement |
| DELETE | `/crew-settlement/:id` | Delete a crew payment settlement (alias) |

### Log sheets

Source: [Server/routes/operations/log-sheet/log-sheet.routes.js](./Server/routes/operations/log-sheet/log-sheet.routes.js)

These routes allow `ADMIN`, `OPERATIONS`, and `DRIVER` roles and are mounted under **both** `/api/v1/operations` and `/api/v1`. Each route suffix below is available with either prefix.

| Method | Route suffix | Purpose |
|---|---|---|
| POST | `/log-sheets/extract-sample-pdf` | Extract/sample a log-sheet PDF |
| POST | `/log-sheets` | Create a log sheet |
| GET | `/log-sheets/:tripId` | Get a trip log sheet |
| PUT | `/log-sheets/:tripId` | Update a trip log sheet |
| POST | `/log-sheets/:tripId/journeys` | Add a journey entry |
| GET | `/trips/:tripId/log-sheet` | Get a trip log sheet (trip-scoped alias) |
| PUT | `/trips/:tripId/log-sheet` | Update a trip log sheet (trip-scoped alias) |
| POST | `/trips/:tripId/log-sheet/journeys` | Add a journey entry (trip-scoped alias) |
| DELETE | `/trips/:tripId/log-sheet/journeys/:entryId` | Delete a journey entry |

### Security checks

Source: [Server/routes/operations/security-check/security-check.routes.js](./Server/routes/operations/security-check/security-check.routes.js)

These routes allow `ADMIN`, `OPERATIONS`, and `DRIVER` roles and are mounted under **both** `/api/v1/operations` and `/api/v1`. Each route suffix below is available with either prefix.

| Method | Route suffix | Purpose |
|---|---|---|
| POST | `/security-checks` | Create a security check |
| GET | `/security-checks/leg/:legId` | Get a check by trip leg |
| GET | `/security-checks/trip/:tripId` | Get checks for a trip |
| GET | `/trips/:tripId/security-check` | Get a trip security check |
| PUT | `/trips/:tripId/security-check` | Update a trip security check |

### Other operations

| Method | Path | Purpose | Source |
|---|---|---|---|
| GET | `/api/v1/operations/document-expiry/vehicles` | List vehicles with expiring documents | [document-expiry routes](./Server/routes/operations/document-expiry/document-expiry.routes.js) |
| GET | `/api/v1/operations/document-expiry/drivers` | List drivers with expiring documents | [document-expiry routes](./Server/routes/operations/document-expiry/document-expiry.routes.js) |
| GET | `/api/v1/operations/tracking/fleet-map` | Get fleet map data | [tracking routes](./Server/routes/operations/tracking/tracking.routes.js) |
| GET | `/api/v1/operations/settlement-vouchers` | List settlement vouchers | [settlement-voucher routes](./Server/routes/operations/settlement-voucher/settlement-voucher.routes.js) |
| GET | `/api/v1/operations/settlement-vouchers/driver-audit` | Get driver settlement audit | [settlement-voucher routes](./Server/routes/operations/settlement-voucher/settlement-voucher.routes.js) |
| POST | `/api/v1/operations/settlement-vouchers/:tripId/settle` | Settle a trip voucher | [settlement-voucher routes](./Server/routes/operations/settlement-voucher/settlement-voucher.routes.js) |

### Reports

Source: [Server/routes/reports/report.routes.js](./Server/routes/reports/report.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/reports/fuel-summary` | Get fuel summary |
| GET | `/api/v1/reports/expense-summary` | Get expense summary |
| GET | `/api/v1/reports/fleet-utilisation` | Get fleet utilisation |
| GET | `/api/v1/reports/driver-detailed-expenses` | Get detailed driver expenses |
| GET | `/api/v1/reports/fuel-consumption-per-bus` | Get fuel consumption per bus |

Report filters may include `start_date`, `end_date`, and `vehicle_id`, depending on the report.

## Driver

Driver endpoints require a bearer token. The route modules do not apply a shared role check; each handler enforces any additional business rules.

| Method | Path | Purpose | Source |
|---|---|---|---|
| GET | `/api/v1/driver/trips` | List the driver's trips | [driver-trip routes](./Server/routes/driver/trip/driver-trip.routes.js) |
| GET | `/api/v1/driver/trips/:id` | Get a trip | [driver-trip routes](./Server/routes/driver/trip/driver-trip.routes.js) |
| POST | `/api/v1/driver/trips/:id/start` | Start a trip | [driver-trip routes](./Server/routes/driver/trip/driver-trip.routes.js) |
| POST | `/api/v1/driver/trips/:id/end` | End a trip | [driver-trip routes](./Server/routes/driver/trip/driver-trip.routes.js) |
| GET | `/api/v1/driver/expense-categories` | List expense categories | [driver-expense routes](./Server/routes/driver/expense/driver-expense.routes.js) |
| POST | `/api/v1/driver/trips/:id/expenses` | Submit a trip expense | [driver-expense routes](./Server/routes/driver/expense/driver-expense.routes.js) |
| GET | `/api/v1/driver/trips/:id/expenses` | List trip expenses | [driver-expense routes](./Server/routes/driver/expense/driver-expense.routes.js) |
| POST | `/api/v1/driver/trips/:id/fuel` | Submit trip fuel details | [driver-fuel routes](./Server/routes/driver/fuel/fuel.routes.js) |
| GET | `/api/v1/driver/trips/:id/fuel` | Get trip fuel details | [driver-fuel routes](./Server/routes/driver/fuel/fuel.routes.js) |
| POST | `/api/v1/driver/trips/:id/location` | Record a trip location | [driver-location routes](./Server/routes/driver/location/location.routes.js) |
| GET | `/api/v1/driver/trips/:id/location/history` | Get trip location history | [driver-location routes](./Server/routes/driver/location/location.routes.js) |
| GET | `/api/v1/driver/trips/:id/stops` | List recorded trip stops | [driver-stop routes](./Server/routes/driver/stop/stop.routes.js) |
| POST | `/api/v1/driver/trips/:id/stops` | Record a trip stop | [driver-stop routes](./Server/routes/driver/stop/stop.routes.js) |
| DELETE | `/api/v1/driver/trips/:id/stops/:stopId` | Delete a trip stop | [driver-stop routes](./Server/routes/driver/stop/stop.routes.js) |

## Notifications

These endpoints require a bearer token; the route module does not apply a shared role check.

Source: [Server/routes/notifications/notification.routes.js](./Server/routes/notifications/notification.routes.js)

| Method | Path | Purpose |
|---|---|---|
| GET | `/api/v1/notifications` | List notifications |
| GET | `/api/v1/notifications/expiry-alerts` | List expiry alerts |
| POST | `/api/v1/notifications/expiry-alerts/check` | Trigger expiry alert check |
| PATCH | `/api/v1/notifications/:id/read` | Mark a notification as read |

## Request and response bodies

### Body and response conventions

- `GET` requests and `DELETE` requests do not require a JSON body. Filters are sent as query parameters; identifiers are sent in the URL.
- `POST`, `PUT`, and `PATCH` requests use JSON unless marked **multipart** below.
- Fields marked required are enforced by route validation or are required by the handler. Optional fields may be omitted.
- Success responses use the common envelope above. `data` is the result returned by that endpoint's service (for example, a resource, an array, a paginated result, or an action result); it is not transformed into one universal data schema.
- Errors use this envelope:

```json
{
  "status": "failed",
  "comment": "<error message>",
  "data": null,
  "errCode": 400,
  "sucCode": null
}
```

### Authentication

| Method and path | Request body | Successful `data` |
|---|---|---|
| POST `/api/v1/auth/login` | `{"username":"<username>","password":"<password>"}`; both required | Login result returned by the auth service (tokens and user details) |
| POST `/api/v1/auth/refresh` | `{"refreshToken":"<refresh-token>"}`; required | Refreshed token result |
| GET `/api/v1/auth/me` | None | Authenticated user profile |

### Admin write requests

Example vehicle-create request:

```json
{
  "registrationNo": "BUS-021",
  "vehicleType": "BUS",
  "makeModel": "Model X",
  "seatCapacity": 45,
  "fuelTankCapacity": 120
}
```

Its response uses the common envelope with HTTP `201`; `data` contains the created vehicle. Vehicle and crew list responses use paginated `data`, for example:

```json
{
  "status": "success",
  "comment": "success",
  "data": {
    "items": [],
    "total": 0,
    "page": 1,
    "limit": 20,
    "totalPages": 0
  },
  "errCode": null,
  "sucCode": 200
}
```

| Method and path | Request body | Successful `data` |
|---|---|---|
| POST `/api/v1/admin/vehicles` | Required: `registrationNo`, `vehicleType`, `makeModel`, `seatCapacity` (integer >= 1), `fuelTankCapacity` (number >= 1). Optional: `seatCategory`, `fuelType`, `averageMileageKmpl`, `defaultDriverId`, `defaultAssistantId`, `insuranceExpiryDate`, `insuranceDocumentUrl`, `lastTyreChangeDate`, `nextTyreChangeDate`, `lastOilChangeDate`, `nextOilChangeDate`, `vehicleBookCopyUrl`, `turnaroundBufferMins`, `notes`. | Created vehicle object |
| PUT `/api/v1/admin/vehicles/:id` | Partial update; supported fields include `makeModel`, `seatCapacity`, `seatCategory`, `fuelType`, `fuelTankCapacity`, `averageMileageKmpl`, `defaultDriverId`, `defaultAssistantId`, `insuranceExpiryDate`, `insuranceDocumentUrl`, `lastTyreChangeDate`, `nextTyreChangeDate`, `lastOilChangeDate`, `nextOilChangeDate`, `vehicleBookCopyUrl`, `turnaroundBufferMins`, `status`, `notes`. | Updated vehicle object |
| POST `/api/v1/admin/vehicles/:id/documents` | Required: `documentType`, `expiryDate` (`YYYY-MM-DD`). Optional: `documentNo`, `fileUrl`. | Created vehicle-document object |
| POST `/api/v1/admin/drivers` | Required: `name`, `nic`, `phone`, licence number (`licenceNo`, `licenseNumber`, or `licence_no`), and valid licence expiry date (`licenceExpiryDate`, `licenseExpiryDate`, or `licence_expiry_date`). Optional: `photoUrl`, `licenceDocumentUrl`, `emergencyContact`, `userId`, `username`, `password`, `allocatedVehicleId`. | Created driver object |
| PUT `/api/v1/admin/drivers/:id` | Partial update; supported fields include `name`, `phone`, `licenceExpiryDate`, `photoUrl`, `licenceDocumentUrl`, `emergencyContact`, `status`, `allocatedVehicleId`, `username`, `password`. | Updated driver object |
| POST `/api/v1/admin/assistants` | Required: `name`, `nic`, `phone`. Optional: `emergencyContact`, `allocatedVehicleId`. | Created assistant object |
| PUT `/api/v1/admin/assistants/:id` | Partial update; supported fields include `name`, `phone`, `emergencyContact`, `status`, `allocatedVehicleId`. | Updated assistant object |
| POST `/api/v1/admin/maintenance-types` | `{"name":"<maintenance type>"}`; name required | Created maintenance-type object |
| PUT `/api/v1/admin/maintenance-types/:id` | Optional `name` and `is_active` | Updated maintenance-type object |
| POST `/api/v1/admin/maintenance` | Required: `vehicle_id`, `service_type`. Optional: `service_date`, `cost`, `odometer_reading`, `next_service_date`, `next_service_odometer`, `notes`, `vehicle_status`. | Created maintenance-record object |

The driver and assistant update endpoints accept partial JSON objects. Only the fields listed above are applied by the service.

### Operations write requests

Trip routes below accept either the `/api/v1/operations` or `/api/v1/admin` prefix.

| Method and path suffix | Request body | Successful `data` |
|---|---|---|
| POST `/trips` | Required: `start_datetime` (or `startDate` / `startDatetime`) and `end_datetime` (or `endDate` / `endDatetime`), both valid dates. Optional: `inquiry_id`/`inquiryId`, `customer_name`/`customerName`, `customer_contact`/`customerContact`, pickup/drop locations, `required_seats`/`requiredSeats`, `required_vehicle_type`/`requiredVehicleType`, `intermediate_locations`/`intermediateLocations`, `special_notes`/`specialNotes`, hire/payment fields, batta fields, and `vehicles` (assignment array) or single vehicle/crew IDs. | Created trip object |
| PUT `/trips/:id` | Partial trip fields as accepted by the trip service | Updated trip object |
| POST `/trips/:id/cancel` | Optional `{"reason":"<reason>"}` | Cancellation result |
| POST `/trips/:id/assign` | Optional `vehicle_id`, `driver_id`, `assistant_id` (IDs); or `vehicles` (array of assignments). | Assignment result |
| POST `/trips/:id/replace-crew` | Required `replacement_reason`; optional nullable `new_driver_id`, `new_assistant_id` | Crew-replacement result |

Other operations:

| Method and path | Request body | Successful `data` |
|---|---|---|
| POST `/api/v1/operations/inquiries/upload` | **Multipart** field `inquiryPdf`, PDF only, maximum 15 MB | Extracted inquiry result |
| POST `/api/v1/operations/bookings` | Required: `hireDate` (`YYYY-MM-DD`), `customerName`, `vehicleId`, `driverId`. Optional: `assistantId`, `hireAmount`, `bookingStatus`, `paymentStatus`, `driverBattaStatus`, `assistantBattaStatus`, plus service-supported booking fields. | Created booking object |
| PUT `/api/v1/operations/bookings/:id` | Partial booking update; supported fields include `hireDate`, `customerName`, `hireAmount`, `bookingStatus`, `paymentStatus`, `driverBattaStatus`, `assistantBattaStatus`. | Updated booking object |
| POST `/api/v1/operations/bookings/:id/cancel` | Optional `{"reason":"<reason>"}` | Cancellation result |
| PATCH `/api/v1/operations/expenses/:id/review` | Required `status` (`APPROVED`, `ADJUSTED`, or `REJECTED`). Optional: `approved_amount` (>= 0), `reviewer_comment`. | Reviewed expense object |
| POST `/api/v1/operations/trips/:id/reimbursements` | Optional: `amount_paid` (> 0), `payment_method` (`CASH`, `BANK_TRANSFER`, `CHEQUE`), `payment_reference`. | Reimbursement voucher object |
| POST `/api/v1/operations/payments/customer` | Required trip ID (`trip_id` or `tripId`). Optional: `customer_name`/`customerName`, `hire_amount`/`hireAmount`, `advance_payment`/`advancePayment`, `payment_status`/`paymentStatus`, `payment_reference`/`paymentReference`, `notes`. | Created customer-payment object |
| PUT `/api/v1/operations/payments/customer/:id` | Partial customer-payment update; accepts the corresponding customer, amount, status, reference, and notes fields above. | Updated customer-payment object |
| POST `/api/v1/operations/payments/crew-settlements` | Required trip ID (`trip_id` or `tripId`). Optional vehicle/driver/assistant IDs, driver/assistant batta amounts, payment statuses/references, `crewType`, `crewId`, `battaAmount`, and `notes`. Singular `/crew-settlement` is an alias. | Created crew-settlement object |
| PUT `/api/v1/operations/payments/crew-settlements/:id` | Partial settlement update; accepts driver/assistant batta, payment status/reference, and `notes` fields. Singular `/crew-settlement/:id` is an alias. | Updated crew-settlement object |
| POST `/api/v1/operations/settlement-vouchers/:tripId/settle` | Optional: `amount_paid` (>= 0), `payment_method`, `payment_reference`. | Settlement result |
| POST `/api/v1/operations/log-sheets` or PUT `/api/v1/operations/log-sheets/:tripId` | Log-sheet JSON. Supported fields include `tripId` or `tripLegId`, `reportingTime`, `remarks`, `startOdometer`, `endOdometer`, `signedByDriver`, `signedByOfficer`, and `fuelConsumedLiters` or `fuelLiters`. | Updated log-sheet result |
| POST `/api/v1/operations/trips/:tripId/log-sheet/journeys` or `/api/v1/operations/log-sheets/:tripId/journeys` | Required: `entryDate` (`YYYY-MM-DD`), `journeyDetails`, `startMeter` (integer >= 0), `endMeter` (integer >= 0). | Created journey-entry object |
| POST `/api/v1/operations/security-checks` | Security-check JSON; include `tripId` or `tripLegId` and checklist fields. | Security-check object |
| PUT `/api/v1/operations/trips/:tripId/security-check` | Optional: `items` (object), `faultsRemarks`, `checkedByDriver`, `checkedByOfficer`; checklist item fields may be supplied inside `items`. | Updated security-check object |
| POST `/api/v1/operations/log-sheets/extract-sample-pdf` | **Multipart** field `file`; maximum 15 MB | Extracted log-sheet data |

For log-sheet and security-check operations, the route modules are also mounted under `/api/v1`; the same suffixes work with that prefix.

### Driver and notification write requests

| Method and path | Request body | Successful `data` |
|---|---|---|
| POST `/api/v1/driver/trips/:id/start` | Required: `start_odometer` (integer >= 0). Optional: `location.latitude`, `location.longitude`, `location.accuracy_meters`, `location.speed_kmh`, `location.heading_deg`; driver may also be identified by `driver_id`. | Updated trip object (includes `started_at`, `completed_at`, `start_latitude`, `start_longitude`) |
| POST `/api/v1/driver/trips/:id/end` | Required: `end_odometer` (integer >= 0). Optional: `location.latitude`, `location.longitude`, `location.accuracy_meters`, `location.speed_kmh`, `location.heading_deg`; driver may also be identified by `driver_id`. | Updated trip object (includes `started_at`, `completed_at`, `end_latitude`, `end_longitude`) |
| POST `/api/v1/driver/trips/:id/expenses` | **Multipart** fields: `category_id` (integer), `amount` (> 0), optional `description`, and up to five `receipts` files (images or PDF, 10 MB per file). | Created expense object |
| POST `/api/v1/driver/trips/:id/fuel` | **Multipart** fields: `litres` (>= 0.1), `amount` (>= 0.1), optional `fuel_station`, `fill_type` (`OPENING_FILL` or `ADDITIONAL`), and optional image `receipt` (max 10 MB). | Created fuel-entry object |
| POST `/api/v1/driver/trips/:id/location` | Required: `latitude`, `longitude`. Optional: `accuracy_meters`, `speed_kmh`, `heading_deg`, `driver_id`. | Recorded location object |
| POST `/api/v1/driver/trips/:id/stops` | Required: `name` (1–150 chars), `arrived_at` (ISO 8601 UTC). Optional: `latitude` (-90..90, paired with `longitude`), `longitude` (-180..180, paired with `latitude`), `accuracy_meters` (>= 0), `odometer` (integer >= trip `start_odometer`), `note` (<= 500 chars), `driver_id`. | Created trip-stop object |
| POST `/api/v1/notifications/expiry-alerts/check` | Optional `{"days":30}`; defaults to 30 days | Alert-check/dispatch result |

`DELETE` endpoints have no request body. Their `data` contains the deletion result returned by the handler (for example, a deleted/soft-deleted indicator or a success message).

### Read response data

The response envelope is consistent, but the `data` shape is endpoint-specific:

- Collection endpoints return arrays or paginated objects. For example, vehicle and crew lists return `items`, `total`, `page`, `limit`, and `totalPages`.
- Detail endpoints return the requested resource object.
- Report, map, alert, and history endpoints return the corresponding service result, commonly an array or aggregate object.
- Action endpoints return the created/updated resource or an action result.

See each linked controller/service for the exact result fields. Most handlers return Sequelize model data directly, so optional associations and fields depend on the operation.

## Validation notes

Route-level validation is applied to many IDs, dates, query parameters, and request-body fields. Invalid requests are rejected by the validation middleware. Consult the linked route and controller/service files for the exact required and optional fields and result details for each operation.

## Route registration sources

The complete set of prefixes and route modules is registered in [Server/app.js](./Server/app.js).
