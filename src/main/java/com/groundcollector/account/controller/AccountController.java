package com.groundcollector.account.controller;

import com.groundcollector.account.model.UserDetails;
import com.groundcollector.account.repository.AccountRepository;
import com.groundcollector.account.service.AccountService;
import com.groundcollector.account.model.Account;
import com.groundcollector.model.Teams;
import com.groundcollector.service.TeamsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;

import javax.validation.Valid;
import java.util.ArrayList;
import java.util.List;

@Controller
public class AccountController {

    @Autowired
    private AccountService accountService;

    @Autowired
    private AccountRepository accountRepository;

    @Autowired
    private PasswordEncoder encoder;

    @Autowired
    private TeamsService teamsService;

    private void populateTeam(Model model) {
        ArrayList<Teams> teamsList = new ArrayList<>();
        teamsService.populateDropdown(teamsList);
        model.addAttribute("teamName", teamsList);
    }

    @GetMapping("account")
    public String getRegistration(@ModelAttribute("account") Account account, Model model) {
        populateTeam(model);
        return "account";
    }

    @PostMapping("account")
    public String addRegistration(@Valid @ModelAttribute("account") Account account,
                                  BindingResult result,
                                  Model model) {
        if (account.getUsername() != null) {
            account.setUsername(account.getUsername().trim());
        }
        if (account.getEmail() != null) {
            account.setEmail(account.getEmail().trim());
        }

        if (account.getPassword() != null && !account.getPassword().equals(account.getMatchingPassword())) {
            result.rejectValue("matchingPassword", "error.account", "Passwords do not match.");
        }

        if (!result.hasFieldErrors("username") && accountRepository.existsByUsername(account.getUsername())) {
            result.rejectValue("username", "error.account", "That username is already taken.");
        }

        if (!result.hasFieldErrors("email") && accountRepository.existsByEmail(account.getEmail())) {
            result.rejectValue("email", "error.account", "An account with that email already exists.");
        }

        if (account.getFavouriteTeam() <= 0) {
            result.rejectValue("favouriteTeam", "error.account", "Please select a favourite team.");
        }

        if (result.hasErrors()) {
            populateTeam(model);
            return "account";
        }

        // Encrypt password
        account.setPassword(encoder.encode(account.getPassword()));

        // Create the account (starts with enabled = 0 until approved by an admin)
        account = accountService.create(account);

        // Add standard user authority role
        List<GrantedAuthority> authorities = new ArrayList<>();
        authorities.add(new SimpleGrantedAuthority("ROLE_USER"));
        UserDetails userDetails = new UserDetails(
                account.getUsername(),
                account.getPassword(),
                authorities);
        accountRepository.createAuthorities(userDetails);

        return "redirect:login?registered=true";
    }

    @GetMapping("accountConfirm")
    public String confirmAccount(@RequestParam("token") String token) {
        accountService.confirmAccount(token);

        return "accountConfirmed";
    }
}
