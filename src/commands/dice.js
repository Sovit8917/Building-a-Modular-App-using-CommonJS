const dice = {

  execute: function (args) {

    const interval = args.interval || 2000;

    const count = args.count || 0; // 0 means infinite

    if (count === 1) {

      console.log("Dice roll: " + (Math.floor(Math.random() * 6) + 1));

      return;

    }

    if (count > 1) {

      let rolls = 0;

      const timer = setInterval(() => {

        console.log("Dice roll: " + (Math.floor(Math.random() * 6) + 1));

        rolls++;

        if (rolls >= count) {

          clearInterval(timer);

          process.exit(0);

        }

      }, interval);

    } else {

      // Infinite rolling (count is 0 or negative)

      setInterval(() => {

        console.log("Dice roll: " + (Math.floor(Math.random() * 6) + 1));

      }, interval);

    }

  },

};

 

module.exports = dice;