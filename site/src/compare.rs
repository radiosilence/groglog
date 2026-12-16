//! The comparison's facts, which the home page's short table and both full
//! tables are drawn from. Each comes from the app's UK App Store or Google Play
//! listing, its privacy policy or its help pages; `GrogLog`'s come from its
//! source. A changed cell means checking its source again, and a full check
//! moves `CHECKED`.

pub const CHECKED: &str = "16 December 2026";

/// `GrogLog` first, then the free apps, then those that cost money.
const APPS: [(&str, &str); 13] = [
    ("GrogLog", "/"),
    (
        "NHS Drink Free Days",
        "https://apps.apple.com/gb/app/nhs-drink-free-days/id1196694906",
    ),
    (
        "MyDrinkaware",
        "https://apps.apple.com/gb/app/mydrinkaware-alcohol-tracker/id901389586",
    ),
    (
        "Try Dry",
        "https://apps.apple.com/gb/app/try-dry-the-dry-january-app/id1441293755",
    ),
    (
        "Drink Less",
        "https://apps.apple.com/gb/app/drink-less/id1020579244",
    ),
    (
        "AlcoGrip",
        "https://apps.apple.com/gb/app/alcogrip/id1608799940",
    ),
    (
        "DrinkControl",
        "https://apps.apple.com/gb/app/drinkcontrol-alcohol-tracker/id456207840",
    ),
    (
        "Reframe",
        "https://apps.apple.com/gb/app/reframe-drink-less-thrive/id1485756576",
    ),
    (
        "Sunnyside",
        "https://apps.apple.com/gb/app/sunnyside-drink-less-alcohol/id1593489083",
    ),
    (
        "Drinker’s Helper",
        "https://apps.apple.com/gb/app/drinkers-helper-drink-less/id1412412188",
    ),
    (
        "Accountable",
        "https://apps.apple.com/gb/app/accountable-alcohol-tracker/id6744294017",
    ),
    (
        "Drylendar",
        "https://apps.apple.com/gb/app/quit-drinking-app-drylendar/id6756030804",
    ),
    (
        "I Am Sober",
        "https://apps.apple.com/gb/app/i-am-sober/id672904239",
    ),
];

const FREE: &[usize] = &[0, 1, 2, 3, 4];
const PAID: &[usize] = &[0, 5, 6, 7, 8, 9, 10, 11, 12];

/// A row: what it asks, and each app's answer in the order of `APPS`. An answer
/// is `text|note`, and an empty one means that none of the app's pages mentions
/// it.
type Row = (&'static str, [&'static str; 13]);

const PRICE: Row = (
    "Price",
    [
        "Free",
        "Free",
        "Free",
        "Free",
        "Free",
        "£2.99|once",
        "Free|Premium from £11.99 a year",
        "From £67.99 a year|after a 7-day trial",
        "£88.99 a year|Premium is £299",
        "Free|DH Plus is £95.99 a year",
        "Free|Pro is £59.99 a year",
        "Free|Premium from £34.99 a year",
        "Free|Sober Plus from £29.99 a year",
    ],
);

const ACCOUNT: Row = (
    "Needs an account",
    [
        "No",
        "No",
        "Yes",
        "Yes",
        "Not stated",
        "No",
        "No",
        "Yes",
        "Yes",
        "Not stated",
        "Not stated",
        "No|only to sync or add friends",
        "Not stated",
    ],
);

const COLLECTS: Row = (
    "Developer collects data",
    [
        "No",
        "Yes|not linked to you",
        "Yes|some linked to you",
        "Yes|some linked to you",
        "Yes|linked to you",
        "Yes|not linked to you",
        "Yes|not linked to you",
        "Yes|some linked to you",
        "Yes|linked to you",
        "Yes|not linked to you",
        "Yes|linked to you",
        "Yes|linked to you",
        "Yes|linked to you",
    ],
);

const GROUPS: &[(&str, &[Row])] = &[
    (
        "Cost",
        &[
            PRICE,
            (
                "Who makes it",
                [
                    "One developer|the source code is public",
                    "UK government",
                    "Charity|funded by donations, including from alcohol companies",
                    "Charity|Alcohol Change UK",
                    "University researchers",
                    "One developer",
                    "Company",
                    "Company",
                    "Company",
                    "Company",
                    "Company",
                    "Company",
                    "Company",
                ],
            ),
        ],
    ),
    (
        "Privacy",
        &[
            ACCOUNT,
            (
                "Where your log is kept",
                [
                    "On your phone|and in your own iCloud, if you sync",
                    "On your phone|anonymous activity is sent to the NHS",
                    "With your Drinkaware account",
                    "On a server in the UK|the app needs a connection",
                    "Sent to the researchers|you can opt out",
                    "On your phone|and in your own iCloud, if you sync",
                    "On your phone",
                    "With your Reframe account",
                    "With your Sunnyside account|not shared with advertisers",
                    "Not stated",
                    "Not stated",
                    "Not stated",
                    "On a server in the USA",
                ],
            ),
            COLLECTS,
            (
                "May track you across other companies’ apps and websites",
                [
                    "No", "Yes", "Yes", "No", "No", "No", "No", "Yes", "No", "Yes", "Yes", "Yes",
                    "No",
                ],
            ),
        ],
    ),
    (
        "Logging a drink",
        &[
            (
                "What you record",
                [
                    "Each drink, with units, calories and cost",
                    "Drinks and drink-free days",
                    "Drinks, units, calories and sleep quality",
                    "Drinks, units, calories and money saved",
                    "Drinks and a daily mood diary",
                    "Drinks and units",
                    "Drinks, units, calories and cost",
                    "Drinks, alongside a 160-day course",
                    "Drinks, in the app or by text message",
                    "Drinks, against your limits",
                    "Drinks, money saved and calories avoided",
                    "Drinks and notes",
                    "Sober days",
                ],
            ),
            (
                "Drinks to choose from",
                [
                    "Over 1,100 by name|with strengths and prices, or add your own",
                    "",
                    "By name and by type",
                    "",
                    "",
                    "Your own list|or scan a label",
                    "By type|your own with Premium",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Suggests what you usually drink at that time",
                ["Yes", "", "", "", "", "", "", "", "", "", "", "", ""],
            ),
            (
                "Home Screen widgets",
                [
                    "Yes|log a drink without opening the app",
                    "",
                    "",
                    "",
                    "",
                    "Yes",
                    "Yes|with Premium",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Lock Screen widgets",
                [
                    "Yes|today against your budget, on iPhone",
                    "",
                    "",
                    "",
                    "",
                    "Yes",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Siri and Shortcuts",
                ["Yes", "", "", "", "", "Yes", "", "", "", "", "", "", ""],
            ),
        ],
    ),
    (
        "Cutting down",
        &[
            (
                "How it helps",
                [
                    "A daily budget that comes down gradually",
                    "Pledges to take days off",
                    "Goals and drink-free days",
                    "Goals, planned drinking and badges",
                    "Goals, plans and games",
                    "Limits you set by day, week or month",
                    "Low-risk limits and dry-day streaks",
                    "Lessons, meditations and games",
                    "A plan for each week",
                    "Limits, pledges and exercises",
                    "Goals to quit, pause or reduce",
                    "A calendar to fill with dry days",
                    "A daily pledge to stay sober",
                ],
            ),
            (
                "Daily budget that comes down by itself",
                [
                    "Yes|three kinds, at a pace you choose",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "Partly|suggests a gradual plan each week",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Warns if a plan is faster than UK guidance",
                ["Yes", "", "", "", "", "", "", "", "", "", "", "", ""],
            ),
            (
                "Shows the date you would reach your target",
                ["Yes", "", "", "", "", "", "", "", "", "", "", "", ""],
            ),
            (
                "Shows what is left of today’s budget",
                [
                    "Yes",
                    "",
                    "",
                    "",
                    "",
                    "Partly|shows today against your limit",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
        ],
    ),
    (
        "Seeing how it is going",
        &[
            (
                "Charts of your progress",
                [
                    "Yes|by day, week and month",
                    "",
                    "Yes",
                    "Yes",
                    "Yes",
                    "Yes",
                    "Yes|longer periods with Premium",
                    "Yes",
                    "Yes",
                    "",
                    "Yes",
                    "",
                    "",
                ],
            ),
            (
                "Today, hour by hour, against yesterday and your usual day",
                ["Yes", "", "", "", "", "", "", "", "", "", "", "", ""],
            ),
            (
                "This week and month against the last",
                [
                    "Yes",
                    "",
                    "Yes|by week",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Dry days and streaks",
                [
                    "Yes", "Yes", "Yes", "Yes", "", "Yes", "Yes", "", "Yes", "Yes", "", "Yes",
                    "Yes",
                ],
            ),
            (
                "Keeps a forgotten day apart from a dry one",
                ["Yes", "", "", "Yes", "", "", "", "", "", "", "", "", ""],
            ),
            (
                "Heart rate and sleep beside what you drank",
                [
                    "Yes|read from your watch",
                    "",
                    "Sleep only|which you rate yourself",
                    "",
                    "",
                    "",
                    "",
                    "Partly|reads sleep, for advice written by AI",
                    "",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Adds drinks to Apple Health",
                [
                    "Yes", "", "", "", "", "Yes", "Yes", "", "", "", "", "Yes", "",
                ],
            ),
        ],
    ),
    (
        "Your log",
        &[
            (
                "Export",
                [
                    "Yes",
                    "",
                    "Yes",
                    "",
                    "",
                    "Yes",
                    "Yes|with Premium",
                    "",
                    "",
                    "",
                    "Yes",
                    "",
                    "",
                ],
            ),
            (
                "Comes back on a new phone",
                [
                    "Yes|through your own iCloud or Google backup",
                    "",
                    "Yes|with your account",
                    "Yes|with your account",
                    "",
                    "Yes|through your own iCloud",
                    "Yes|with Premium",
                    "Yes|with your account",
                    "Yes|with your account",
                    "",
                    "",
                    "Yes|with an account",
                    "Yes|with Sober Plus",
                ],
            ),
        ],
    ),
    (
        "Support and reminders",
        &[
            (
                "Reminders",
                [
                    "No",
                    "Yes",
                    "Yes",
                    "Yes",
                    "",
                    "Yes",
                    "Yes|with Premium",
                    "",
                    "Yes",
                    "",
                    "",
                    "",
                    "",
                ],
            ),
            (
                "Coaching",
                [
                    "No",
                    "",
                    "",
                    "Yes|by email",
                    "",
                    "",
                    "",
                    "Yes|costs extra",
                    "Yes",
                    "",
                    "Yes|by AI",
                    "",
                    "",
                ],
            ),
            (
                "Community",
                [
                    "No",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "",
                    "Yes",
                    "Yes",
                    "Yes|with DH Plus",
                    "Yes",
                    "Yes|friends you add",
                    "Yes",
                ],
            ),
        ],
    ),
    (
        "Phones and watches",
        &[
            (
                "iPhone",
                [
                    "iOS 26 or later",
                    "iOS 15 or later",
                    "iOS 17 or later",
                    "iOS 16.4 or later",
                    "iOS 14 or later",
                    "iOS 18 or later",
                    "iOS 17.4 or later",
                    "iOS 16.4 or later",
                    "iOS 15.1 or later",
                    "iOS 11 or later",
                    "iOS 16.4 or later",
                    "iOS 18 or later",
                    "iOS 15.1 or later",
                ],
            ),
            (
                "Android",
                [
                    "Yes|direct download, not on Google Play",
                    "Yes",
                    "Yes",
                    "Yes",
                    "",
                    "",
                    "Yes",
                    "Yes",
                    "Yes",
                    "",
                    "Yes",
                    "",
                    "Yes",
                ],
            ),
            (
                "Apple Watch app",
                [
                    "No", "", "", "", "", "Yes", "", "Yes", "", "", "", "", "Yes",
                ],
            ),
        ],
    ),
];

pub struct Cell {
    pub text: &'static str,
    pub note: &'static str,
    /// `GrogLog`'s own column.
    pub us: bool,
}

pub struct Table {
    pub label: &'static str,
    pub apps: Vec<(&'static str, &'static str)>,
    pub groups: Vec<Group>,
}

pub struct Group {
    pub name: &'static str,
    pub rows: Vec<(&'static str, Vec<Cell>)>,
}

fn cell(row: &Row, app: usize) -> Cell {
    let (text, note) = row.1[app].split_once('|').unwrap_or((row.1[app], ""));
    Cell {
        text,
        note,
        us: app == 0,
    }
}

fn table(label: &'static str, shown: &[usize]) -> Table {
    Table {
        label,
        apps: shown.iter().map(|&app| APPS[app]).collect(),
        groups: GROUPS
            .iter()
            .map(|(name, rows)| Group {
                name,
                rows: rows
                    .iter()
                    .map(|row| (row.0, shown.iter().map(|&app| cell(row, app)).collect()))
                    .collect(),
            })
            .collect(),
    }
}

pub fn free() -> Table {
    table("GrogLog and the free apps", FREE)
}

pub fn paid() -> Table {
    table("GrogLog and the paid apps", PAID)
}

/// Every app's price, whether it needs an account and whether its developer
/// collects data, for the home page.
pub fn brief() -> Vec<(&'static str, [Cell; 3])> {
    APPS.iter()
        .enumerate()
        .map(|(app, (name, _))| {
            (
                *name,
                [&PRICE, &ACCOUNT, &COLLECTS].map(|row| cell(row, app)),
            )
        })
        .collect()
}
