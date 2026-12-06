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
        # Temporal Account: account with single, fully defined open-close validity period
        name = "Income:Salary:Initech",
        open = 2025-01-01,  # this is optional, if missing, then open from the beginning of time
        close = 2026-01-01, # this is optional, if missing, then open 'til the end of time
    },
    {
        # Temporal Account: account with single, open ended validity period
        name = "Income:Salary:Acme·Inc",
        open = 2026-01-01,
    },
    {
        # Temporal Account: sporadic open spans
        name = "Expenses:Tax",
        spans = [
            # A span must have both 'open' and 'close' defined
            { open = 2026-01-01, close = 2026-01-31 },
            { open = 2027-01-01, close = 2027-01-31 },
        ],
    },
    # These inherit the open and close settings from the parent account
    "Expenses:Tax:Property:Cottage",
    "Expenses:Tax:Property:House",
]
"#;
