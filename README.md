# ShopApp — Clean Architecture Flutter Example

A production-quality Flutter project demonstrating **Clean Architecture** with feature-based folder structure, **Use Cases as the single home of business logic**, and a custom `Result<T>` type instead of third-party functional packages.

---

## Table of Contents

- [What Is a Use Case?](#what-is-a-use-case)
- [Why Use Cases?](#why-use-cases)
- [Real-World Analogy](#real-world-analogy)
- [Another Example — Withdrawal Use Case](#another-example--withdrawal-use-case)
- [Project Features](#project-features)
- [Architecture Overview](#architecture-overview)
- [Layer Responsibilities](#layer-responsibilities)
- [Class Diagram](#class-diagram)
- [Request Flow Diagram](#request-flow-diagram)
- [Apply Coupon Flow (detailed)](#apply-coupon-flow-detailed)
- [Result Type](#result-type)
- [Folder Structure](#folder-structure)
- [Running the App](#running-the-app)
- [Demo Credentials & Coupons](#demo-credentials--coupons)

---

## What Is a Use Case?

A **Use Case** (also called an *Interactor*) is a single class that represents one specific action a user can perform in the system.

```
One action  →  One class  →  One call() method
```

Every use case answers the question:  
> *"What should the system do when the user wants to [action]?"*

Examples from this project:

| User Action | Use Case Class |
|---|---|
| User taps "Sign In" | `LoginUseCase` |
| User taps "Register" | `RegisterUseCase` |
| User taps "Add to Cart" | `AddItemUseCase` |
| User taps "Apply Coupon" | `ApplyCouponUseCase` |
| App needs the price total | `CalculateFinalPriceUseCase` |

Every use case implements the same contract:

```dart
abstract class UseCase<ReturnType, Params> {
  Future<Result<ReturnType>> call(Params params);
}
```

---

## Why Use Cases?

Without use cases, business logic tends to leak everywhere:

```
❌ Without use cases
──────────────────────────────────────────────────────
Cubit/ViewModel  →  validates input
                 →  checks cart total
                 →  calls Repository
                 →  calculates discount
                 →  updates UI state

Problem: if you add a second screen or a background job
         that does the same action, you copy-paste the logic.
         A bug fix must be applied in N places.
```

```
✅ With use cases
──────────────────────────────────────────────────────
Cubit/ViewModel  →  calls UseCase
                        UseCase  →  validates input
                                 →  checks cart total
                                 →  calls Repository
                                 →  calculates discount
                 →  updates UI state

Benefit: the logic lives in exactly ONE place.
         Any caller (UI, background job, test) gets the
         same guaranteed behaviour for free.
```

### The three rules enforced in this project

| Rule | How it is applied |
|---|---|
| **One use case per action** | Each file in `domain/usecases/` handles exactly one thing |
| **All business logic inside the use case** | Cubits never validate or compute — they only call and react |
| **Validation via `Validations` utility** | No hardcoded rules inside use cases; rules live in `core/utils/validations.dart` |

---

## Real-World Analogy

Think of a **bank teller window**.

- The **customer** (UI / Cubit) walks up and says *"I want to withdraw $200"*.
- The **teller** (Use Case) handles the request:
  1. Checks the customer's ID (validate input)
  2. Checks the account balance (business rule)
  3. Asks the vault (Repository / DataSource) for the cash
  4. Prints a receipt (returns a `Result`)
- The **vault** (DataSource) just stores and retrieves money — it has no opinion on whether a withdrawal is allowed.

The customer never goes directly to the vault. The vault never decides whether a withdrawal is valid. The teller is the only one who knows the rules.

---

## Another Example — Withdrawal Use Case

Imagine adding a **Bank** feature. Here is how a `WithdrawMoneyUseCase` would look following the same pattern:

```dart
// domain/usecases/withdraw_money_usecase.dart

class WithdrawMoneyUseCase extends UseCase<Account, WithdrawParams> {
  final AccountRepository _repository;

  WithdrawMoneyUseCase(this._repository);

  @override
  Future<Result<Account>> call(WithdrawParams params) async {
    // 1. Validate amount format (from Validations utility)
    final amountResult = Validations.validatePositiveAmount(params.amount);
    if (amountResult case Err(:final failure)) return Err(failure);

    // 2. Business rule: cannot withdraw more than daily limit
    if (params.amount > 5000) {
      return const Err(
        WithdrawalFailure('Amount exceeds the daily withdrawal limit of \$5,000.'),
      );
    }

    // 3. Fetch current account from repository
    final accountResult = await _repository.getAccount(params.accountId);
    if (accountResult case Err(:final failure)) return Err(failure);
    final account = (accountResult as Ok<Account>).value;

    // 4. Business rule: insufficient funds
    if (account.balance < params.amount) {
      return Err(
        WithdrawalFailure(
          'Insufficient funds. Available: \$${account.balance.toStringAsFixed(2)}',
        ),
      );
    }

    // 5. Delegate the actual deduction to the repository
    return _repository.withdraw(
      accountId: params.accountId,
      amount: params.amount,
    );
  }
}

class WithdrawParams extends Equatable {
  final String accountId;
  final double amount;

  const WithdrawParams({required this.accountId, required this.amount});

  @override
  List<Object?> get props => [accountId, amount];
}
```

Notice what the **Cubit** does — nothing more:

```dart
// presentation/cubit/account_cubit.dart

Future<void> withdraw(String accountId, double amount) async {
  emit(const AccountLoading());

  final result = await _withdrawMoneyUseCase(
    WithdrawParams(accountId: accountId, amount: amount),
  );

  switch (result) {
    case Ok(:final value):
      emit(AccountLoaded(value));
    case Err(:final failure):
      emit(AccountError(failure.message));
  }
}
```

The Cubit has zero knowledge of validation rules, daily limits, or balance checks. It only knows: *call the use case, react to the result.*

---

## Project Features

### Feature 1 — Auth

| Use Case | Input | Business Logic |
|---|---|---|
| `LoginUseCase` | email, password | Validates email format, password rules, then delegates to repo |
| `RegisterUseCase` | name, email, password, confirm | Validates all fields + password match before registering |
| `LogoutUseCase` | — | Clears session via repo |
| `GetCurrentUserUseCase` | — | Returns active session or `NotAuthenticatedFailure` |

### Feature 2 — Cart with Discount

| Use Case | Input | Business Logic |
|---|---|---|
| `GetAvailableProductsUseCase` | — | Fetches product catalog |
| `GetCartItemsUseCase` | — | Returns current cart |
| `AddItemUseCase` | productId, qty | Guards qty > 0, delegates to repo |
| `RemoveItemUseCase` | productId | Delegates; cubit re-validates coupon eligibility after |
| `ApplyCouponUseCase` | code, subtotal | Validates format → checks **cart ≥ $500** → checks no duplicate → validates code with repo |
| `CalculateFinalPriceUseCase` | items, coupon? | Pure math, no repo — returns full price breakdown |

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────┐
│                    PRESENTATION LAYER                   │
│                                                         │
│   LoginPage  RegisterPage  CartPage                     │
│        │          │           │                         │
│   AuthCubit ──────────── CartCubit                      │
│   (AuthState)             (CartState)                   │
└──────────────┬────────────────┬────────────────────────-┘
               │  calls         │  calls
               ▼                ▼
┌─────────────────────────────────────────────────────────┐
│                     DOMAIN LAYER                        │
│                 (pure Dart, no Flutter)                 │
│                                                         │
│   Entities           Use Cases         Repository       │
│  ──────────        ────────────        Interfaces       │
│  UserEntity        LoginUseCase    ◄── AuthRepository   │
│  ProductEntity     RegisterUseCase ◄── CartRepository   │
│  CartItemEntity    ApplyCouponUseCase                   │
│  CouponEntity      CalculatePrice...                    │
│  PriceBreakdown    ...                                  │
│                                                         │
│         Validations (core/utils)                        │
│         Result<T>   (core/result)                       │
│         Failures    (core/errors)                       │
└──────────────┬────────────────┬────────────────────────-┘
               │  implemented   │  implemented
               ▼  by            ▼  by
┌─────────────────────────────────────────────────────────┐
│                      DATA LAYER                         │
│                                                         │
│   AuthRepositoryImpl      CartRepositoryImpl            │
│          │                       │                      │
│   AuthLocalDataSource     CartLocalDataSource            │
│   (mock session + users)  (mock catalog + coupons)      │
└─────────────────────────────────────────────────────────┘
```

**Dependency rule:** arrows point inward only.  
Data knows about Domain. Domain knows nothing about Data or Flutter.

---

## Layer Responsibilities

| Layer | Knows About | Must NOT Know About |
|---|---|---|
| **Domain** | Entities, Use Case logic, Repository interfaces | Flutter widgets, HTTP, databases |
| **Data** | Domain interfaces, models, datasources | UI state, Cubits |
| **Presentation** | Cubits, states, widgets | Repository implementations, datasources |

---

## Class Diagram

```mermaid
classDiagram
    direction TB

    %% ── Core ──────────────────────────────────────────────
    class Result~T~ {
        <<sealed>>
        +fold(onErr, onOk) R
        +isOk bool
        +isErr bool
    }
    class Ok~T~ {
        +value T
    }
    class Err~T~ {
        +failure Failure
    }
    Result <|-- Ok
    Result <|-- Err

    class Failure {
        <<abstract>>
        +message String
    }
    class ValidationFailure
    class AuthFailure
    class CouponFailure
    class CartBelowMinimumFailure
    Failure <|-- ValidationFailure
    Failure <|-- AuthFailure
    Failure <|-- CouponFailure
    CouponFailure <|-- CartBelowMinimumFailure

    class Validations {
        <<utility>>
        +validateEmail(email) Result~String~
        +validatePassword(password) Result~String~
        +validateName(name) Result~String~
        +validateCouponCode(code) Result~String~
        +validateCartTotalForCoupon(subtotal) Result~double~
        -minimumCartTotalForCoupon = 500.0
    }

    %% ── Auth Domain ───────────────────────────────────────
    class UserEntity {
        +id String
        +name String
        +email String
        +createdAt DateTime
    }
    class AuthRepository {
        <<interface>>
        +login(email, password) Result~UserEntity~
        +register(name, email, password) Result~UserEntity~
        +logout() Result~void~
        +getCurrentUser() Result~UserEntity~
    }
    class LoginUseCase {
        +call(LoginParams) Result~UserEntity~
    }
    class RegisterUseCase {
        +call(RegisterParams) Result~UserEntity~
    }
    class LogoutUseCase {
        +call(NoParams) Result~void~
    }
    class GetCurrentUserUseCase {
        +call(NoParams) Result~UserEntity~
    }
    LoginUseCase --> AuthRepository
    LoginUseCase --> Validations
    RegisterUseCase --> AuthRepository
    RegisterUseCase --> Validations
    LogoutUseCase --> AuthRepository
    GetCurrentUserUseCase --> AuthRepository

    %% ── Auth Data ─────────────────────────────────────────
    class AuthRepositoryImpl {
        -dataSource AuthLocalDataSource
    }
    class AuthLocalDataSource {
        <<interface>>
        +login(email, password) UserModel
        +register(name, email, password) UserModel
        +logout() void
        +getCurrentUser() UserModel
    }
    AuthRepositoryImpl ..|> AuthRepository
    AuthRepositoryImpl --> AuthLocalDataSource

    %% ── Auth Presentation ─────────────────────────────────
    class AuthCubit {
        +login(email, password)
        +register(name, email, password, confirm)
        +logout()
        +checkAuthStatus()
    }
    AuthCubit --> LoginUseCase
    AuthCubit --> RegisterUseCase
    AuthCubit --> LogoutUseCase
    AuthCubit --> GetCurrentUserUseCase

    %% ── Cart Domain ───────────────────────────────────────
    class ProductEntity {
        +id String
        +name String
        +price double
        +category String
    }
    class CartItemEntity {
        +product ProductEntity
        +quantity int
        +subtotal double
    }
    class CouponEntity {
        +code String
        +discountPercentage double
        +description String
    }
    class PriceBreakdownEntity {
        +subtotal double
        +discountAmount double
        +discountPercentage double
        +finalPrice double
        +hasDiscount bool
    }
    CartItemEntity --> ProductEntity

    class CartRepository {
        <<interface>>
        +getAvailableProducts() Result~List~ProductEntity~~
        +getCartItems() Result~List~CartItemEntity~~
        +addItem(productId, qty) Result~void~
        +removeItem(productId) Result~void~
        +validateCoupon(code) Result~CouponEntity~
    }
    class ApplyCouponUseCase {
        +call(ApplyCouponParams) Result~CouponEntity~
    }
    class CalculateFinalPriceUseCase {
        +call(CalculatePriceParams) Result~PriceBreakdownEntity~
    }
    ApplyCouponUseCase --> CartRepository
    ApplyCouponUseCase --> Validations
    CalculateFinalPriceUseCase ..> CartItemEntity
    CalculateFinalPriceUseCase ..> CouponEntity

    %% ── Cart Data ─────────────────────────────────────────
    class CartRepositoryImpl {
        -dataSource CartLocalDataSource
    }
    class CartLocalDataSource {
        <<interface>>
        +getAvailableProducts() List~ProductModel~
        +getCartItems() List~CartItemModel~
        +addItem(productId, qty) void
        +removeItem(productId) void
        +validateCoupon(code) CouponModel
    }
    CartRepositoryImpl ..|> CartRepository
    CartRepositoryImpl --> CartLocalDataSource

    %% ── Cart Presentation ─────────────────────────────────
    class CartCubit {
        +loadCart()
        +addItem(productId)
        +removeItem(productId)
        +applyCoupon(code)
        +removeCoupon()
    }
    CartCubit --> ApplyCouponUseCase
    CartCubit --> CalculateFinalPriceUseCase
    CartCubit --> CartRepository
```

---

## Request Flow Diagram

This shows the journey of a single user action through all layers:

```mermaid
sequenceDiagram
    actor User
    participant UI as LoginPage (Widget)
    participant Cubit as AuthCubit
    participant UC as LoginUseCase
    participant Val as Validations
    participant Repo as AuthRepository
    participant DS as AuthLocalDataSource

    User->>UI: Taps "Sign In"
    UI->>Cubit: login(email, password)
    Cubit->>Cubit: emit(AuthLoading)
    Cubit->>UC: call(LoginParams)

    UC->>Val: validateEmail(email)
    Val-->>UC: Ok(validEmail) or Err(ValidationFailure)

    UC->>Val: validatePassword(password)
    Val-->>UC: Ok(password) or Err(ValidationFailure)

    UC->>Repo: login(validEmail, password)
    Repo->>DS: login(email, password)
    DS-->>Repo: UserModel (or throws exception)
    Repo-->>UC: Ok(UserEntity) or Err(AuthFailure)

    UC-->>Cubit: Result<UserEntity>

    alt Ok
        Cubit->>Cubit: emit(AuthAuthenticated(user))
        Cubit-->>UI: state = AuthAuthenticated
        UI-->>User: Navigate to CartPage
    else Err
        Cubit->>Cubit: emit(AuthFailureState(message))
        Cubit-->>UI: state = AuthFailureState
        UI-->>User: Show error banner
    end
```

---

## Apply Coupon Flow (detailed)

This is the most logic-heavy flow in the app — all of it lives inside `ApplyCouponUseCase`:

```mermaid
flowchart TD
    A([User enters coupon code\nand taps Apply]) --> B[CartCubit.applyCoupon]
    B --> C[Compute cart subtotal\nfrom current items]
    C --> D[ApplyCouponUseCase.call]

    D --> E{Validations.\nvalidateCouponCode}
    E -- Err: empty / bad format --> F([Show error:\nInvalid format])
    E -- Ok: validCode --> G

    G{Validations.\nvalidateCartTotalForCoupon\nsubtotal ≥ $500?}
    G -- Err: below $500 --> H([Show error:\nCart must reach $500])
    G -- Ok --> I

    I{alreadyHasCoupon?}
    I -- Yes --> J([Show error:\nCoupon already applied])
    I -- No --> K

    K[CartRepository.\nvalidateCoupon\ncodeExists in mock map?]
    K -- Not found --> L([Show error:\nInvalid or expired coupon])
    K -- Found --> M[Return CouponEntity]

    M --> N[CartCubit receives Ok coupon]
    N --> O[CalculateFinalPriceUseCase\nsubtotal × discountPercentage]
    O --> P[emit CartLoaded with\nappliedCoupon + priceBreakdown]
    P --> Q([UI shows discount badge\nand updated total])

    style F fill:#fdd,stroke:#c00
    style H fill:#fdd,stroke:#c00
    style J fill:#fdd,stroke:#c00
    style L fill:#fdd,stroke:#c00
    style Q fill:#dfd,stroke:#090
```

---

## Result Type

Instead of a third-party package, this project uses a hand-written sealed class:

```dart
// lib/core/result/result.dart

sealed class Result<T> {
  bool get isOk  => this is Ok<T>;
  bool get isErr => this is Err<T>;

  R fold<R>(
    R Function(Failure failure) onErr,
    R Function(T value) onOk,
  ) => switch (this) {
    Ok(:final value)   => onOk(value),
    Err(:final failure) => onErr(failure),
  };
}

final class Ok<T>  extends Result<T> { final T value;   const Ok(this.value); }
final class Err<T> extends Result<T> { final Failure failure; const Err(this.failure); }
```

Consumed with Dart 3 pattern matching — no `.fold()` nesting required:

```dart
switch (result) {
  case Ok(value: final coupon):
    // use coupon
  case Err(:final failure):
    emit(SomeErrorState(failure.message));
}
```

---

## Folder Structure

```
lib/
├── main.dart
├── app.dart
│
├── core/
│   ├── di/
│   │   └── injection_container.dart   ← get_it wiring
│   ├── errors/
│   │   └── failures.dart              ← all Failure subclasses
│   ├── result/
│   │   └── result.dart                ← Result<T>, Ok<T>, Err<T>
│   ├── usecases/
│   │   └── usecase.dart               ← UseCase<T,P> base + NoParams
│   └── utils/
│       └── validations.dart           ← all validation rules (single source of truth)
│
└── features/
    ├── auth/
    │   ├── domain/
    │   │   ├── entities/user_entity.dart
    │   │   ├── repositories/auth_repository.dart      ← interface
    │   │   └── usecases/
    │   │       ├── login_usecase.dart
    │   │       ├── register_usecase.dart
    │   │       ├── logout_usecase.dart
    │   │       └── get_current_user_usecase.dart
    │   ├── data/
    │   │   ├── models/user_model.dart
    │   │   ├── datasources/auth_local_datasource.dart  ← mock data
    │   │   └── repositories/auth_repository_impl.dart
    │   └── presentation/
    │       ├── cubit/auth_cubit.dart
    │       ├── cubit/auth_state.dart
    │       ├── widgets/
    │       │   ├── auth_form_field.dart
    │       │   ├── auth_button.dart
    │       │   ├── auth_header.dart
    │       │   └── auth_error_banner.dart
    │       └── pages/
    │           ├── login_page.dart
    │           └── register_page.dart
    │
    └── cart/
        ├── domain/
        │   ├── entities/
        │   │   ├── product_entity.dart
        │   │   ├── cart_item_entity.dart
        │   │   ├── coupon_entity.dart
        │   │   └── price_breakdown_entity.dart
        │   ├── repositories/cart_repository.dart       ← interface
        │   └── usecases/
        │       ├── get_available_products_usecase.dart
        │       ├── get_cart_items_usecase.dart
        │       ├── add_item_usecase.dart
        │       ├── remove_item_usecase.dart
        │       ├── apply_coupon_usecase.dart
        │       └── calculate_final_price_usecase.dart
        ├── data/
        │   ├── models/
        │   │   ├── product_model.dart
        │   │   ├── cart_item_model.dart
        │   │   └── coupon_model.dart
        │   ├── datasources/cart_local_datasource.dart  ← mock data
        │   └── repositories/cart_repository_impl.dart
        └── presentation/
            ├── cubit/cart_cubit.dart
            ├── cubit/cart_state.dart
            ├── widgets/
            │   ├── cart_item_card.dart
            │   ├── coupon_input_section.dart
            │   ├── cart_summary.dart
            │   ├── empty_cart_widget.dart
            │   └── product_catalog_section.dart
            └── pages/cart_page.dart
```

---

## Running the App

```bash
flutter pub get
flutter run
```

---

## Demo Credentials & Coupons

### Login Accounts

| Email | Password |
|---|---|
| john.doe@example.com | Password123! |
| jane.smith@example.com | SecurePass456! |
| alice.johnson@example.com | Qwerty789! |

### Coupon Codes

> Cart total must exceed **$500** before any coupon can be applied.

| Code | Discount |
|---|---|
| `SAVE20` | 20% off |
| `SUMMER30` | 30% off |
| `VIP50` | 50% off |
| `FIRST15` | 15% off |

**Tip:** Add an iPhone 15 Pro ($999.99) to your cart, then try `SAVE20`.
