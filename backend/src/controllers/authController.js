const authService = require("../services/authService");

async function login(req, res, next) {
  try {
    const { email, password } = req.body;
    const { token, user } = await authService.login(email, password);
    res.status(200).json({
      success: true,
      data: { token, user },
      message: "Login successful",
    });
  } catch (err) {
    next(err);
  }
}

async function me(req, res, next) {
  try {
    const user = await authService.getCurrentUser(req.user.userId);
    res.status(200).json({
      success: true,
      data: { user },
      message: "Current user retrieved successfully",
    });
  } catch (err) {
    next(err);
  }
}

// Stateless JWT: logout is enforced client-side by discarding the token.
// If a server-side blacklist is needed later (e.g. immediate revocation),
// add a token-blacklist store here without changing the route contract.
async function logout(req, res) {
  res.status(200).json({
    success: true,
    data: null,
    message: "Logged out successfully",
  });
}

module.exports = { login, me, logout };
