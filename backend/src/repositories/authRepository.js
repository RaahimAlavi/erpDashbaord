const { users } = require("./dummyData");

async function findUserByEmail(email) {
  const useDummy = process.env.USE_DUMMY_DATA === "true";

  if (useDummy) {
    return (
      users.find(
        (u) => u.email.toLowerCase() === email.toLowerCase()
      ) || null
    );
  }

  throw new Error(
    "Real database mode not yet implemented - awaiting schema."
  );
}

async function findUserById(id) {
  const useDummy = process.env.USE_DUMMY_DATA === "true";

  if (useDummy) {
    return users.find((u) => u.id === Number(id)) || null;
  }

  throw new Error(
    "Real database mode not yet implemented - awaiting schema."
  );
}

module.exports = {
  findUserByEmail,
  findUserById,
};