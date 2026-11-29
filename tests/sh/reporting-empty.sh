#
# Tackler-NG 2026
# SPDX-License-Identifier: Apache-2.0
#

set -e -o pipefail

source $TEST_DIR/lib/utils.sh


###
### REPORTING: HIDE-EMPTY
###
module=reporting/hide-empty


#####################################################################
#
# test: 5e62094f-0b87-47a1-b834-30e391baf63a
# desc: conf: hide-empty = false
rm -f $OUTPUT_DIR/*
test_name=hide-false
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../ok.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --group-by=year

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} txt reg "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result $module ${test_name} json reg "."
cmp_result $module ${test_name} txn equity "."
cmp_result $module ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: b10a4b1d-f62f-4352-879e-0dc10e985e81
# desc: cli: hide-empty = false
rm -f $OUTPUT_DIR/*
test_name=hide-false-cli
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --hide-empty=false

echo -n "check:"
cmp_result_ref $module "hide-false" ${test_name} txt bal "."
cmp_result_ref $module "hide-false" ${test_name} txt balgrp "."
cmp_result_ref $module "hide-false" ${test_name} txt reg "."
cmp_result_ref $module "hide-false" ${test_name} json bal "."
cmp_result_ref $module "hide-false" ${test_name} json balgrp "."
cmp_result_ref $module "hide-false" ${test_name} json reg "."
cmp_result_ref $module "hide-false" ${test_name} txn equity "."
cmp_result_ref $module "hide-false" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 1cc92752-042d-475e-aea9-0b2ee74a0e14
# desc: conf: hide-empty = true
rm -f $OUTPUT_DIR/*
test_name=hide-true
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*"

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result_ref $module "hide-false" ${test_name} txt reg "."
cmp_result_ref $module "hide-false" ${test_name} json reg "."
cmp_result_ref $module "hide-false" ${test_name} txn equity "."
cmp_result_ref $module "hide-false" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 82fba3a4-e5eb-4eac-bd10-3c8e7e3dc3da
# desc: cli: hide-empty
rm -f $OUTPUT_DIR/*
test_name=hide-true-cli
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../ok.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --group-by=year \
    --hide-empty

echo -n "check:"
cmp_result_ref $module "hide-true" ${test_name} txt bal "."
cmp_result_ref $module "hide-true" ${test_name} txt balgrp "."
cmp_result_ref $module "hide-true" ${test_name} json bal "."
cmp_result_ref $module "hide-true" ${test_name} json balgrp "."
cmp_result_ref $module "hide-false" ${test_name} txt reg "."
cmp_result_ref $module "hide-false" ${test_name} json reg "."
cmp_result_ref $module "hide-false" ${test_name} txn equity "."
cmp_result_ref $module "hide-false" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 56d4fc0d-7be6-4bd7-a58f-18c4fd27008c
# desc: cli: hide-empty = true
rm -f $OUTPUT_DIR/*
test_name=hide-true-cli-true
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../ok.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --group-by=year \
    --hide-empty=true

echo -n "check:"
cmp_result_ref $module "hide-true" ${test_name} txt bal "."
cmp_result_ref $module "hide-true" ${test_name} txt balgrp "."
cmp_result_ref $module "hide-true" ${test_name} json bal "."
cmp_result_ref $module "hide-true" ${test_name} json balgrp "."
cmp_result_ref $module "hide-false" ${test_name} txt reg "."
cmp_result_ref $module "hide-false" ${test_name} json reg "."
cmp_result_ref $module "hide-false" ${test_name} txn equity "."
cmp_result_ref $module "hide-false" ${test_name} txn identity "."
echo ": ok"


#####################################################################
#
# test: b6c557a4-f23d-403c-b246-10ad37ba85ff
# desc: type=flat, hide-empty = false
rm -f $OUTPUT_DIR/*
test_name=flat-hide-false
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-flat.toml \
    --input.file $SUITE_PATH/$module/hide-empty.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --hide-empty=false

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result_ref $module "hide-false" ${test_name} txn equity "."
cmp_result_ref $module "hide-false" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 1dfae74e-ea06-42bb-b346-c7bb52b64874
# desc: hide-all: false
rm -f $OUTPUT_DIR/*
test_name=hide-all
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-all.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --hide-empty=false

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result $module ${test_name} txn equity "."
cmp_result $module ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 2cb29d3c-ecbd-4be4-8e84-58c085d99549
# desc: hide-all: hide = true
rm -f $OUTPUT_DIR/*
test_name=hide-all-true
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-all.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*"

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result_ref $module "hide-all" ${test_name} txn equity "."
cmp_result_ref $module "hide-all" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: fbb699d9-f918-4604-bfde-09ebb4d56ce3
# desc: hide-top-bottom: false
rm -f $OUTPUT_DIR/*
test_name=hide-top-bottom
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-top-bottom.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --hide-empty=false

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result $module ${test_name} txn equity "."
cmp_result $module ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: d637c070-a9cf-427b-a435-f71b19acc555
# desc: hide-top-bottom: hide = true
rm -f $OUTPUT_DIR/*
test_name=hide-top-bottom-true
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-top-bottom.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*"

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result_ref $module "hide-top-bottom" ${test_name} txn equity "."
cmp_result_ref $module "hide-top-bottom" ${test_name} txn identity "."
echo ": ok"

#####################################################################
#
# test: 6fbcc84d-a2ca-469b-b104-83252df5649d
# desc: hide-empty-comm
rm -f $OUTPUT_DIR/*
test_name=hide-empty-comm
echo "test: $module/$test_name: "

$TACKLER_SH \
    --config $SUITE_PATH/$module/../hide-empty.toml \
    --input.file $SUITE_PATH/$module/hide-empty-comm.txn \
    --output.dir $OUTPUT_DIR \
    --output.prefix ${test_name} \
    --accounts "a.*" "e.*" \
    --price.lookup-type=last-price \
    --hide-empty=true

echo -n "check:"
cmp_result $module ${test_name} txt bal "."
cmp_result $module ${test_name} txt balgrp "."
cmp_result $module ${test_name} json bal "."
cmp_result $module ${test_name} json balgrp "."
cmp_result $module ${test_name} txn equity "."
cmp_result $module ${test_name} txn identity "."
echo ": ok"
