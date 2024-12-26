const referenceDate = new Date('2001-01-01T00:00:00Z');

function unixToswiftTimestamp(unixTimestamp) {
    return (unixTimestamp - referenceDate) / 1000;
}

function swiftToUnixTimestamp(swiftTimestamp) {
    return swiftTimestamp * 1000 + referenceDate;
}

module.exports = {
    swiftToUnixTimestamp,
    unixToswiftTimestamp
};