/*
 * Tackler-NG 2026
 * SPDX-License-Identifier: Apache-2.0
 */
use crate::config::items::Timestamp;
use crate::config::spec_items::AccountSpec;
use crate::config::toml_datetime_to_zoned;
use crate::tackler;
use jiff::ZonedDateTime;

pub(crate) type Timespans = Vec<(Option<ZonedDateTime>, Option<ZonedDateTime>)>;

#[derive(Debug, Clone, Eq, PartialEq, Default)]
pub(crate) struct Account {
    pub(crate) timespans: Option<Timespans>,
    pub(crate) spec: AccountSpec,
}
impl Account {
    pub(crate) fn is_temporal(&self) -> bool {
        self.timespans.is_some()
    }

    pub(crate) fn from(name: &str) -> Self {
        Account {
            timespans: None,
            spec: AccountSpec::from_str(name),
        }
    }
    pub(crate) fn try_with(acc_spec: AccountSpec, ts: &Timestamp) -> Result<Self, tackler::Error> {
        let mut timespans_opt = if let Some(raw_spans) = &acc_spec.timespans {
            assert!(acc_spec.open.is_none());
            assert!(acc_spec.close.is_none());

            let mut v = raw_spans
                .iter()
                .map(
                    |i| -> Result<(ZonedDateTime, ZonedDateTime), tackler::Error> {
                        let open = toml_datetime_to_zoned(&i.open, ts)?;
                        let close = toml_datetime_to_zoned(&i.close, ts)?;
                        Ok((open, close))
                    },
                )
                .collect::<Result<Vec<(ZonedDateTime, ZonedDateTime)>, tackler::Error>>()?;

            v.sort_unstable_by(|a, b| a.0.cmp(&b.0));

            let overlapping =
                v.iter()
                    .fold((false, None), |c: (bool, Option<&ZonedDateTime>), i| {
                        if c.0 {
                            (true, c.1)
                        } else if let Some(close) = c.1 {
                            if close.gt(&i.0) {
                                (true, Some(close))
                            } else {
                                (false, Some(&i.1))
                            }
                        } else {
                            (false, Some(&i.1))
                        }
                    });

            if overlapping.0 {
                let msg = format!("Account '{}' has overlapping timespans", acc_spec.name);
                return Err(msg.into());
            }

            let ov = v.into_iter().map(|i| (Some(i.0), Some(i.1))).collect();
            Some(ov)
        } else if acc_spec.open.is_some() || acc_spec.close.is_some() {
            assert!(acc_spec.timespans.is_none());

            let open = acc_spec
                .open
                .map(|open| toml_datetime_to_zoned(&open, ts))
                .transpose()?;
            let close = acc_spec
                .close
                .map(|close| toml_datetime_to_zoned(&close, ts))
                .transpose()?;

            Some(vec![(open, close)])
        } else {
            None
        };

        if let Some(timespans) = &mut timespans_opt {
            let inverted = timespans.iter().position(|v| {
                if let Some(open) = &v.0
                    && let Some(close) = &v.1
                {
                    close.lt(open)
                } else {
                    false
                }
            });
            if inverted.is_some() {
                let msg = format!("Account '{}' has inverted timespan", acc_spec.name);
                return Err(msg.into());
            }
            let no_gap = timespans.iter().position(|v| {
                if let Some(open) = &v.0
                    && let Some(close) = &v.1
                {
                    open.eq(close)
                } else {
                    false
                }
            });
            if no_gap.is_some() {
                let msg = format!(
                    "Account '{}' has timespan with no span: open and close are same",
                    acc_spec.name
                );
                return Err(msg.into());
            }
        }

        let a: Account = Account {
            timespans: timespans_opt,
            spec: acc_spec,
        };
        Ok(a)
    }
    pub(crate) fn is_open(&self, ts: &ZonedDateTime) -> bool {
        if let Some(timespans) = &self.timespans {
            timespans
                .iter()
                .position(|i| {
                    let open = i.0.as_ref();
                    let close = i.1.as_ref();
                    let open_ok = if let Some(open) = open {
                        ts.gt(open) || ts.eq(open)
                    } else {
                        true // It's open from the beginning of time
                    };
                    let close_ok = if let Some(close) = close {
                        ts.lt(close)
                    } else {
                        true // It's open until the end of time
                    };
                    open_ok && close_ok
                })
                .is_some()
        } else {
            // Plain old account, no open-close information, it's open
            true
        }
    }
}
#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    // test: 153b0817-7c48-4050-980f-7a39cf68ced3
    // desc: AccountSpec combinations (plain, open, open-close, close, timespans)
    #[allow(clippy::too_many_lines)]
    fn test_ok_conf() {
        let confs = [
            (
                r#"
                name = "a:b:c"
                "#,
                vec![("2026-10-20T01:02:03[UTC]", true)],
            ),
            (
                r#"
                name = "a:b:c"
                open = 2026-10-20
                close = 2026-10-21
                "#,
                vec![
                    ("2026-10-20T00:00:00[UTC]", true),
                    ("2026-10-19T00:00:00[UTC]", false),
                    ("2026-10-21T00:00:00[UTC]", false),
                ],
            ),
            (
                r#"
                name = "a:b:c"
                close = 2026-10-21
                "#,
                vec![
                    ("2026-10-19T00:00:00[UTC]", true),
                    ("2026-10-21T00:00:00[UTC]", false),
                ],
            ),
            (
                r#"
                name = "a:b:c"
                open = 2026-10-20
                "#,
                vec![
                    ("2026-10-19T00:00:00[UTC]", false),
                    ("2026-10-21T00:00:00[UTC]", true),
                ],
            ),
            (
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2025-10-20, close = 2025-10-21 },
                    { open = 2026-10-20, close = 2026-10-21 },
                ]
                "#,
                vec![
                    ("2025-10-19T00:00:00[UTC]", false),
                    ("2025-10-20T01:02:03[UTC]", true),
                    ("2025-10-21T00:00:00[UTC]", false),
                    ("2026-06-21T00:00:00[UTC]", false),
                    ("2026-10-19T00:00:00[UTC]", false),
                    ("2026-10-20T01:02:03[UTC]", true),
                    ("2026-10-21T00:00:00[UTC]", false),
                ],
            ),
            (
                // test: a73002a6-6483-43a7-bafb-959577d42633
                // desc: provided date, default time and offset
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2025-01-01, close = 2026-01-01 },
                    { open = 2026-01-01, close = 2027-01-01 },
                ]
                "#,
                vec![
                    ("2024-12-31T00:00:00[UTC]", false),
                    ("2026-01-01T00:00:00[UTC]", true),
                    ("2027-01-01T00:00:00[UTC]", false),
                ],
            ),
            (
                // test: 0dafdf9e-382b-4e82-b8ce-868b7adfcc6d
                // desc: provided date and time, default offset
                r#"
                name = "a:b:c"
                open = 2026-10-20 12:13:14.999
                close = 2026-10-21
                "#,
                vec![
                    ("2026-10-20T12:13:14.998[UTC]", false),
                    ("2026-10-20T12:13:14.999[UTC]", true),
                    ("2026-10-21T00:00:00[UTC]", false),
                ],
            ),
            (
                // test: 603463f7-9502-4878-bb7b-ba4c2c5f88c7
                // desc: provided date, time and offset
                r#"
                name = "a:b:c"
                open = 2026-10-20T12:13:14.999+02:00
                close = 2026-10-21
                "#,
                vec![
                    ("2026-10-20T10:13:14.998[UTC]", false),
                    ("2026-10-20T10:13:14.999[UTC]", true),
                    ("2026-10-21T00:00:00[UTC]", false),
                ],
            ),
        ];
        for (count, conf) in (1..).zip(confs) {
            let acc_spec: AccountSpec = toml::from_str(conf.0).unwrap(/*:test:*/);
            let res = Account::try_with(acc_spec, &Timestamp::default());

            let acc = res.unwrap(/*:test:*/);

            for (span_number, timespan) in (1..).zip(&conf.1) {
                let ts: ZonedDateTime = timespan.0.parse().unwrap(/*:test:*/);
                assert_eq!(
                    acc.is_open(&ts),
                    timespan.1,
                    "\nOffending test number: {count}, timespan number: {span_number}\n",
                );
            }
        }
    }
    #[test]
    // test: 444f381b-7d23-420b-a7ab-614f1b9075f0
    // desc: AccountSpecs with logic errors
    #[allow(clippy::too_many_lines)]
    fn test_err_conf() {
        let confs = [
            (
                r#"
                name = "a:b:c"
                open = 2026-10-21
                close = 12:13:14.999
                "#,
                "datetime",
            ),
            (
                r#"
                name = "a:b:c"
                open = 2026-10-21
                close = 2026-10-20
                "#,
                "inverted",
            ),
            (
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2024-01-01, close = 2024-02-01 },
                    { open = 2025-02-01, close = 2025-01-01 },
                    { open = 2026-01-01, close = 2026-02-01 },
                ]
                "#,
                "inverted",
            ),
            (
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2024-01-01, close = 2024-02-01 },
                    { open = 2026-01-01, close = 2026-02-01 },
                    { open = 2025-01-01, close = 2026-02-01 },
                ]
                "#,
                "overlapping",
            ),
            (
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2024-01-01, close = 2024-02-01 },
                    { open = 2026-01-01, close = 2026-02-01 },
                    { open = 2024-01-01, close = 2025-02-01 },
                ]
                "#,
                "overlapping",
            ),
            (
                r#"
                name = "a:b:c"
                timespans = [
                    { open = 2025-01-01, close = 2025-02-01 },
                    { open = 2026-01-01, close = 2026-02-01 },
                    { open = 2026-01-02, close = 2026-01-03 },
                ]
                "#,
                "overlapping",
            ),
        ];
        for (count, conf) in (1..).zip(confs) {
            let acc_spec: AccountSpec = toml::from_str(conf.0).unwrap(/*:test:*/);
            let res = Account::try_with(acc_spec, &Timestamp::default());

            if let Err(e) = res {
                assert!(
                    e.to_string().contains(conf.1),
                    "\nOffending test number: {count}\n",
                );
            } else {
                panic!("Test case should be Err");
            }
        }
    }
}
