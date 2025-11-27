import "dotenv/config";

const myName = process.env.MY_NAME || "Unknown";
const favoriteColor = process.env.FAVORITE_COLOR || "Unknown";

console.log(`Hello, my name is ${myName}`);
console.log(`My favorite color is ${favoriteColor}`);
