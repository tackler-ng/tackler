#
# Tackler-NG 2026
# SPDX-License-Identifier: Apache-2.0
#

set -e -o pipefail

source $TEST_DIR/lib/utils.sh


###
### REPORTING: Accounts
###
module=reporting/accounts

#####################################################################
#
# basic-01
#
# test: 471c68df-734e-476c-80f1-aa7f2b170a81
# description:
#  - "basic accounts export functionality"
#  - "sorting order of accounts in reports"
rm -f $OUTPUT_DIR/*
test_name=basic-01
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/accounts.toml \
    --input.file $SUITE_PATH/$module/basic-01.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --exports "accounts" \

echo -n "check:"
cmp_result $module ${test_name} toml accounts "."
echo ": ok"


#####################################################################
#
# strict-01
#
# test: 5cf98224-cf9a-4455-90ea-9a0916c5ee2e
# description:
#  - "generated accounts.toml can be used as part of configuration"
#  - "accounts export by configuration"
rm -f $OUTPUT_DIR/*
rm -f $SUITE_PATH/$module/strict-01.accounts.toml
test_name=strict-01
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/accounts.toml \
    --input.file $SUITE_PATH/$module/basic-01.txn \
    --output.dir $SUITE_PATH/$module \
    --output.prefix ${test_name} \
    --exports "accounts" \

# test: 2fe1dd09-fefc-4a19-ad2b-03bf77c73bf5
# desc: account selector doesn't afffect the account export
$TACKLER_SH \
    --config $SUITE_PATH/$module/strict-by-accounts.toml \
    --input.file $SUITE_PATH/$module/basic-01.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix $test_name

echo -n "check:"
cmp_result $module ${test_name} txn identity "."
cmp_result $module ${test_name} toml accounts "."
echo ": ok"


#####################################################################
#
# temporal-01
#
# test: 52645bfa-b7e4-4883-be27-2c3319519957
# description:
#  - "different temporal definitions"
rm -f $OUTPUT_DIR/*
test_name=temporal-01
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/temporal/conf/temporal.toml \
    --input.file $SUITE_PATH/$module/temporal/txns/temporal-01.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \

echo -n "check:"
cmp_result $module ${test_name} txt reg "."
echo ": ok"

#####################################################################
#
# temporal-02
#
# test: c2cdd883-886c-414b-a96d-0b846dc5ab2d
# description:
#  - "invalid transactions, with strict = false"
rm -f $OUTPUT_DIR/*
test_name=temporal-02
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/temporal/conf/temporal.toml \
    --input.fs.dir $SUITE_PATH/$module/temporal/txns \
    --strict.mode false \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \

echo -n "check:"
cmp_result $module ${test_name} txt reg "."
echo ": ok"

#####################################################################
#
# temporal-03
#
# test: 46dcfdd0-84ce-438b-a42a-371a7f009de6
# description:
#  - "account export with temporal settings"
#  - "Full existing accounts settings with new account"
#  - "Generated accounts.toml with temporal definitions is valid"
rm -f $OUTPUT_DIR/*
rm -f $SUITE_PATH/$module/temporal/conf/temporal-03.accounts.toml
test_name=temporal-03
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/temporal/conf/temporal.toml \
    --input.file $SUITE_PATH/$module/temporal/txns/unknown-account.txn \
    --strict.mode false \
    --output.dir $SUITE_PATH/$module/temporal/conf/ \
    --output.prefix ${test_name} \
    --reports "" \
    --exports accounts \

$TACKLER_SH \
    --config $SUITE_PATH/$module/temporal/conf/by-test.toml \
    --input.file $SUITE_PATH/$module/temporal/txns/unknown-account.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix $test_name \
    --exports accounts identity \

echo -n "check:"
cmp_result $module ${test_name} txn identity "."
cmp_result $module ${test_name} toml accounts "."
echo ": ok"
