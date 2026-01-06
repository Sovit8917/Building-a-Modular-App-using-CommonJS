import { describe, test, expect, vi } from "vitest";
import fs from "fs";
import path from "path";

// Test dice module functionality and its usage in main.js
describe("CommonJS Module", () => {
  test("dice module exports execute function", () => {
    const diceModule = require("../src/commands/dice");
    expect(typeof diceModule.execute).toBe("function");
  });

  test("dice module execute function accepts args parameter", () => {
    const sourceCode = fs.readFileSync(
      path.resolve(__dirname, "../src/commands/dice.js"),
      "utf-8"
    );
    expect(sourceCode).toMatch(/function \(args\)/);
  });

  test("dice module uses Math.random and Math.floor for dice rolling", () => {
    const sourceCode = fs.readFileSync(
      path.resolve(__dirname, "../src/commands/dice.js"),
      "utf-8"
    );
    expect(sourceCode).toMatch(/Math\.random/);
    expect(sourceCode).toMatch(/Math\.floor/);
  });

  test("dice module uses setInterval for timing", () => {
    const sourceCode = fs.readFileSync(
      path.resolve(__dirname, "../src/commands/dice.js"),
      "utf-8"
    );
    expect(sourceCode).toMatch(/setInterval/);
  });

  test("dice module single roll produces correct format", () => {
    const diceModule = require("../src/commands/dice");
    let capturedOutput = "";
    const originalLog = console.log;
    console.log = (msg) => {
      capturedOutput = msg;
    };

    diceModule.execute({ count: 1 });

    console.log = originalLog;

    expect(capturedOutput).toMatch(/^Dice roll: \d$/);
    const diceValue = parseInt(capturedOutput.split(": ")[1]);
    expect(diceValue).toBeGreaterThanOrEqual(1);
    expect(diceValue).toBeLessThanOrEqual(6);
  });

  test("dice module handles infinite rolling", () => {
    const sourceCode = fs.readFileSync(
      path.resolve(__dirname, "../src/commands/dice.js"),
      "utf-8"
    );
    expect(sourceCode).toMatch(/count \|\| 0/);
  });

  test("main.js imports dice module correctly", () => {
    const mainSource = fs.readFileSync(
      path.resolve(__dirname, "../src/main.js"),
      "utf-8"
    );
    expect(mainSource).toMatch(/require\("\.\/commands\/dice"\)/);
  });

  test("main.js calls dice.execute with correct parameters", () => {
    const mainSource = fs.readFileSync(
      path.resolve(__dirname, "../src/main.js"),
      "utf-8"
    );
    expect(mainSource).toMatch(
      /dice\.execute\(\{ interval: 2000, count: 0 \}\)/
    );
  });

  test("main.js executes dice module automatically", () => {
    const mainSource = fs.readFileSync(
      path.resolve(__dirname, "../src/main.js"),
      "utf-8"
    );
    expect(mainSource).toMatch(/dice\.execute/);
  });
});
