#include <./core/utils/http.cpp>
#include <QString>

// MANAGE SESSIONS

// need to store jwt token locally

// "username":"jeffrey",
//     "password":"jeffrey"
bool signInUser(const QString &username, const QString &password) {

  QString url = "http://localhost:3000";

  //   HTTP::GET(url);
  //

  return true;
}

bool registerUser() { return true; }

bool signOutUser() { return true; }

std::string token() { return "lakjsdlkajds"; }
