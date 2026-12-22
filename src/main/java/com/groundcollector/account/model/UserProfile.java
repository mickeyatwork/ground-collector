package com.groundcollector.account.model;

public class UserProfile {

    private int id;
    private String username;
    private String email;
    private String firstName;
    private String lastName;
    private int favouriteTeam;

    public int getId() {
        return id;
    }

    public void setId(int id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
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

    public int getFavouriteTeam() {
        return favouriteTeam;
    }

    public void setFavouriteTeam(int favouriteTeam) {
        this.favouriteTeam = favouriteTeam;
    }
}
