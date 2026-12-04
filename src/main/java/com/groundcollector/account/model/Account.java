package com.groundcollector.account.model;

import javax.validation.constraints.Email;
import javax.validation.constraints.NotEmpty;
import javax.validation.constraints.NotNull;

public class Account {

    @NotNull
    @NotEmpty(message = "Username is required.")
    private String username;

    @NotNull
    @NotEmpty(message = "First name is required.")
    private String firstName;

    @NotNull
    @NotEmpty(message = "Last name is required.")
    private String lastName;

    @NotNull
    @NotEmpty(message = "Password is required.")
    private String password;
    private String matchingPassword;
    private int enabled;

    @NotNull
    @NotEmpty(message = "Email is required.")
    @Email(message = "Please enter a valid email address.")
    private String email;

    @NotNull
    private int favouriteTeam;

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getFirstName() {
        return firstName;
    }

    public void setFirstName(String firstName) {
        this.firstName = firstName;
    }

    public String getLastName() {
        return lastName;
    }

    public void setLastName(String lastName) {
        this.lastName = lastName;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getMatchingPassword() {
        return matchingPassword;
    }

    public void setMatchingPassword(String matchingPassword) {
        this.matchingPassword = matchingPassword;
    }

    public int getEnabled() {
        return enabled;
    }

    public void setEnabled(int enabled) {
        this.enabled = enabled;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public int getFavouriteTeam() {
        return favouriteTeam;
    }

    public void setFavouriteTeam(int favouriteTeam) {
        this.favouriteTeam = favouriteTeam;
    }
}
