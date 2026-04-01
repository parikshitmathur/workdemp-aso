/* SELLER BASIC INFO */
CREATE TABLE Sellers (
    SellerID INT IDENTITY PRIMARY KEY,

    -- Ye unique seller code hoga: BAK2026021234
    UniqueSellerCode VARCHAR(20) UNIQUE NULL,

    FullName VARCHAR(100),
    Email VARCHAR(150) UNIQUE,
    Phone VARCHAR(20) UNIQUE,

    -- Password ko hash karke store karenge
    PasswordHash VARCHAR(255),

    -- Bakery / Organizer / HomeBaker
    Category VARCHAR(20),

    EmailOTP VARCHAR(10),
    OTPExpiry DATETIME,

    ResetOTP VARCHAR(10),
    ResetExpiry DATETIME,

    IsEmailVerified BIT DEFAULT 0,
    CreatedAt DATETIME DEFAULT GETDATE()
);

/* SELLER PROFILE DETAILS */
CREATE TABLE SellerDetails (
    SellerID INT UNIQUE,

    ShopName VARCHAR(150),
    AddressLine VARCHAR(255),
    Pincode VARCHAR(10),
    ProfileImage VARCHAR(255),

    CompletionPercent INT DEFAULT 0,
    IsProfileComplete BIT DEFAULT 0
);
