/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */
package models;

import java.time.LocalDateTime;
import java.util.Date;

/**
 *
 * @author Admin
 */
public class Recipe {

    private int recipeId;
    private String title;
    private String description;
    private String moderationStatus;
    private String moderationNote;
    public String getDescription(){return description;}
    public void setDescription(String value){description=value;}
    public String getModerationStatus(){return moderationStatus;}
    public void setModerationStatus(String value){moderationStatus=value;}
    public String getModerationNote(){return moderationNote;}
    public void setModerationNote(String value){moderationNote=value;}
    private String ingredients;
    private String steps;
    private String image;
    private int cookingTime;
    private String difficulty;
    private LocalDateTime createdAt;
    private boolean isActive;
    private Integer servings;
    private String videoUrl;
    private Integer viewCount;
    private Integer likeCount;

    private Account account;
    private Category category;

    public Recipe() {
    }

    public Recipe(int recipeId, String title, String ingredients, String steps, String image, int cookingTime, String difficulty, LocalDateTime createdAt, boolean isActive, Integer servings, String videoUrl, Integer viewCount, Integer likeCount, Account account, Category category) {
        this.recipeId = recipeId;
        this.title = title;
        this.ingredients = ingredients;
        this.steps = steps;
        this.image = image;
        this.cookingTime = cookingTime;
        this.difficulty = difficulty;
        this.createdAt = createdAt;
        this.isActive = isActive;
        this.servings = servings;
        this.videoUrl = videoUrl;
        this.viewCount = viewCount;
        this.likeCount = likeCount;
        this.account = account;
        this.category = category;
    }

    public int getRecipeId() {
        return recipeId;
    }

    public void setRecipeId(int recipeId) {
        this.recipeId = recipeId;
    }

    public String getTitle() {
        return title;
    }

    public void setTitle(String title) {
        this.title = title;
    }

    public String getIngredients() {
        return ingredients;
    }

    public void setIngredients(String ingredients) {
        this.ingredients = ingredients;
    }

    public String getSteps() {
        return steps;
    }

    public void setSteps(String steps) {
        this.steps = steps;
    }

    public String getImage() {
        return image;
    }

    public void setImage(String image) {
        this.image = image;
    }

    public int getCookingTime() {
        return cookingTime;
    }

    public void setCookingTime(int cookingTime) {
        this.cookingTime = cookingTime;
    }

    public String getDifficulty() {
        return difficulty;
    }

    public void setDifficulty(String difficulty) {
        this.difficulty = difficulty;
    }

    public LocalDateTime getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(LocalDateTime createdAt) {
        this.createdAt = createdAt;
    }

//    public boolean isIsActive() {
//        return isActive;
//    }
//
//    public void setIsActive(boolean isActive) {
//        this.isActive = isActive;
//    }
    public boolean isActive() {
        return isActive;
    }

    public void setActive(boolean active) {
        this.isActive = active;
    }

    public Integer getServings() {
        return servings;
    }

    public void setServings(Integer servings) {
        this.servings = servings;
    }

    public String getVideoUrl() {
        return videoUrl;
    }

    public void setVideoUrl(String videoUrl) {
        this.videoUrl = videoUrl;
    }

    public Integer getViewCount() {
        return viewCount;
    }

    public void setViewCount(Integer viewCount) {
        this.viewCount = viewCount;
    }

    public Integer getLikeCount() {
        return likeCount;
    }

    public void setLikeCount(Integer likeCount) {
        this.likeCount = likeCount;
    }

    public Account getAccount() {
        return account;
    }

    public void setAccount(Account account) {
        this.account = account;
    }

    public Category getCategory() {
        return category;
    }

    public void setCategory(Category category) {
        this.category = category;
    }

}
