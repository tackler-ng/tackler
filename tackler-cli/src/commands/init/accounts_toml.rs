/*
 * Tackler-NG 2025-2026
 * SPDX-License-Identifier: Apache-2.0
 */

pub(super) const TXT: &str = r#"#
# Tackler journal account definitions
#
# For full documentation, see:
# https://tackler.fi/docs/tackler/latest/reference/accounts-toml/
#
accounts = [
    "Assets:Cash",
    "Assets:Coins",
    "Expenses:Food:Fast-Food",
    "Expenses:Sweets:Candy",
    "Expenses:Sweets:Ice·Cream",
    "Liabilities:Visa:4012_8888_8888_1881",
    "Welcome:Message",
    "Messages",
    "Equity:Balance",
    {
        # Temporal Account with fully defined '[..)' open-close validity period
        # The account was open for full year of 2025
        name = "Income:Salary:Initech",
        open = 2025-01-01,
        close = 2026-01-01,
    },
    {
        # Temporal Account with half-defined '[..' validity period
        # The account was opened Jan 1st 2026, transactions on Jan 1st 2026 or
        # after that are valid
        name = "Income:Salary:Acme·Inc",
        open = 2026-01-01,
    },
    {
        # Temporal Account with half-defined '..)' validity period
        # The account is closed on Jan 1st 2025, transactions on Jan 1st 2025 or
        # after that are invalid
        name = "Assets:Accounts:BOA",
        close = 2025-01-01,
    },
    {
        # Temporal Account with intraday precision
        name = "Expenses:New·Years·Eve:Fireworks",
        # with time, timezone offset is based on configured default
        open = 2026-12-31 22:00:00,
         # with time and offset
        close = 2027-01-01 02:00:00+02:00,
    },
    {
        # Temporal Account with sporadic timespans
        name = "Expenses:Tax",
        timespans = [
            # A timespan must have both 'open' and 'close' defined
            # Valid tax payment season is January (for years 2026 and 2027)
            { open = 2026-01-01, close = 2026-02-01 },
            { open = 2027-01-01, close = 2027-02-01 },
        ],
    },
    # These inherit the open and close settings from the parent account
    "Expenses:Tax:Property:Cottage",
    "Expenses:Tax:Property:House",
]
"#;
