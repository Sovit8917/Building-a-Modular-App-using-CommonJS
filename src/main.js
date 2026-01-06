const dice = require("./commands/dice");

 

console.log("Starting dice roller...");

console.log("Rolling dice every 2 seconds. Press Ctrl+C to stop.\n");

 

// Start rolling dice automatically

dice.execute({ interval: 2000, count: 0 }); // count: 0 means infinite