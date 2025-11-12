import { LightningElement } from 'lwc';
import USER_ID from "@salesforce/user/Id";
import getMCandSCDetails from '@salesforce/apex/AccountMainContractorController.getMCandSCDetails';
import getUserContact from '@salesforce/apex/AccountMainContractorController.getUserContact';
import ComplianceURL from '@salesforce/label/c.ComplianceURL';

export default class GConnectTaskList extends LightningElement {

    totalEngagedContractor = 0;
    drivingCheckCount = 0;
    drivingCheckPercentage = 0;
    rightToWorkCheckCount = 0;
    rightToWorkCheckPercentage = 0;
    backgroundCheckCount = 0;
    backgroundCheckPercentage = 0;
    toxicologyCheckCount = 0;
    toxicologyCheckPercentage = 0;
    drivingLicenceExpirationCount = 0;
    drivingLicenceExpirationPercentage = 0;
    rightToWorkExpirationCount = 0;
    rightToWorkExpirationPercentage = 0;
    progressBarAllTask = '';
    arrayOfProfilePicDLVerify = [];
    arrayOfProfilePicRTWVerify = [];
    arrayOfProfilePicBGVerify = [];
    arrayOfProfilePicToxicologyVerify = [];
    arrayOfProfilePicDLExpiration = [];
    arrayOfProfilePicRTWExpiration = [];
    ComplianceURL = ComplianceURL;
    

    tasks = [
        { id: 1, name: 'Validate Driving Licence Evidence', type: 'Compliance Validation', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=validDL', profilePics: '' },
        { id: 2, name: 'Validate Right To Work Evidence', type: 'Compliance Validation', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=validRTW' , profilePics: ''},
        { id: 3, name: 'Toxicology Check Evidence', type: 'Onboarding Evidence', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=validToxicology' , profilePics: ''},
        { id: 4, name: 'Background Check Evidence', type: 'Onboarding Evidence', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=validBGC' , profilePics: ''},
        { id: 5, name: 'Driving Licence Expiration', type: 'Document Expiry', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=expiredDL', profilePics: ''},
        { id: 6, name: 'Right To Work Expiration', type: 'Document Expiry', score: 0, scoreStyle: '', link: this.ComplianceURL + 'complianceFilter=expiredRTW' , profilePics: ''}
    ];



    connectedCallback() {
        getUserContact({ userId: USER_ID })
            .then(result => {
                this.contactId = result;

                getMCandSCDetails({ contactId: this.contactId,scStatusList: null })
                    .then(result => {
                        this.data = JSON.parse(JSON.stringify(result));

                        for (let x in this.data) {
                            if (this.data[x].SC_Status__c == 'Engaged') {
                                this.totalEngagedContractor++;

                            }else{
                                continue;
                            }

                            if (this.data[x].isDriving_License_Verify__c && this.data[x].SC_Status__c == 'Engaged') {
                                this.drivingCheckCount++;
                            } else {   
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                 this.arrayOfProfilePicDLVerify.push(profilePicData);
                            }

                            if (this.data[x].is_Right_to_Work_Verify__c && this.data[x].SC_Status__c == 'Engaged') {
                                this.rightToWorkCheckCount++;
                            } else {   
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                this.arrayOfProfilePicRTWVerify.push(profilePicData);
                            }

                            if (this.data[x].isBackground_Check__c && this.data[x].SC_Status__c == 'Engaged' && this.data[x].Background_Check_Status__c == 'Passed') {
                                this.backgroundCheckCount++;
                            } else {   
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                this.arrayOfProfilePicBGVerify.push(profilePicData);
                            }

                            if (this.data[x].isToxicology_Validate__c && this.data[x].SC_Status__c == 'Engaged' && this.data[x].Toxicology_Status__c == 'Passed') {
                                this.toxicologyCheckCount++;
                            } else {   
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                this.arrayOfProfilePicToxicologyVerify.push(profilePicData);
                            }

                            // Formula field checks for expiration
                            if (this.data[x].DL_Expiration__c == 'Expired' && this.data[x].SC_Status__c == 'Engaged') {
                                this.drivingLicenceExpirationCount++;
                              
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                this.arrayOfProfilePicDLExpiration.push(profilePicData);
                            }

                            if (this.data[x].RTW_Expiration__c == 'Expired' && this.data[x].SC_Status__c == 'Engaged') {
                                this.rightToWorkExpirationCount++;
                              
                                let profilePicData = {
                                    id: this.data[x].Id,
                                    ProfilePic:  this.data[x].hasOwnProperty('ProfilePic_Base64') ? this.data[x].ProfilePic_Base64 : ''
                                }
                                this.arrayOfProfilePicRTWExpiration.push(profilePicData);
                                console.log('this.arrayOfProfilePicRTWExpiration : ',this.arrayOfProfilePicRTWExpiration);
                            }
                        }
                    

                        // Calculate percentages for all checks
                        if (this.totalEngagedContractor > 0) {
                            this.drivingCheckPercentage = Math.floor((this.drivingCheckCount / this.totalEngagedContractor) * 100);
                            this.rightToWorkCheckPercentage = Math.floor((this.rightToWorkCheckCount / this.totalEngagedContractor) * 100);
                            this.backgroundCheckPercentage = Math.floor((this.backgroundCheckCount / this.totalEngagedContractor) * 100);
                            this.toxicologyCheckPercentage = Math.floor((this.toxicologyCheckCount / this.totalEngagedContractor) * 100);
                            this.drivingLicenceExpirationPercentage = Math.floor((this.drivingLicenceExpirationCount / this.totalEngagedContractor) * 100);
                            this.rightToWorkExpirationPercentage = Math.floor((this.rightToWorkExpirationCount / this.totalEngagedContractor) * 100);
                        }

                    
                        this.updateTaskScoreStyles();
                    })
                    .catch(error => {
                        console.error('Error fetching contractor details:', error);
                    });
            });
    }
    

    updateTaskScoreStyles() {
        // Function to get bar color based on percentage
        const getBarColor = (percentage) => {
            if (percentage <= 33) return 'var(--color-chart-danger);'; // Red for 1-33%
            if (percentage <= 79) return 'var(--color-button-verify-pending-bg);' // Yellow for 34-79%
            return 'var(--color-button-verified-bg);'; // Green for 80% and above
        };

        const updateStyle = (taskname,percentage) => {
            let barColor = getBarColor(percentage);
            let width = `${percentage}%`;
            return { progressStyle: `width: ${width}; background-color: ${barColor};` };
        };

        const isProfileVisible = (percentage) => {
            if (percentage <= 33) return true; // Red for 1-33%
            if (percentage <= 79) return true; // Yellow for 34-79%
            return false; // Green for 80% and above
        };
        

        const updateStyleForProfilePic = (percentage) => {
            let pp = isProfileVisible(percentage);
            return { value: pp };
        };

        // Update the tasks styles based on their respective percentages
        this.tasks = this.tasks.map(task => {
            let profilePicsArray = [];
            switch (task.name) {
                case 'Validate Driving Licence Evidence':
                profilePicsArray = this.arrayOfProfilePicDLVerify.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.drivingCheckPercentage) , score: this.totalEngagedContractor - this.drivingCheckCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.drivingCheckPercentage)};
                case 'Validate Right To Work Evidence':
                profilePicsArray = this.arrayOfProfilePicRTWVerify.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.rightToWorkCheckPercentage) , score: this.totalEngagedContractor - this.rightToWorkCheckCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.rightToWorkCheckPercentage)};
                case 'Background Check Evidence':
                profilePicsArray = this.arrayOfProfilePicBGVerify.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.backgroundCheckPercentage) , score: this.totalEngagedContractor - this.backgroundCheckCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.backgroundCheckPercentage)};
                case 'Toxicology Check Evidence':
                profilePicsArray = this.arrayOfProfilePicToxicologyVerify.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.toxicologyCheckPercentage) , score: this.totalEngagedContractor - this.toxicologyCheckCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.toxicologyCheckPercentage)};
                case 'Driving Licence Expiration':
                profilePicsArray = this.arrayOfProfilePicDLExpiration.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.drivingLicenceExpirationPercentage) , score: this.drivingLicenceExpirationCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.drivingLicenceExpirationPercentage)};
                case 'Right To Work Expiration':
                profilePicsArray = this.arrayOfProfilePicRTWExpiration.slice(0, 2);
                    return { ...task, ...updateStyle(task.name, this.rightToWorkExpirationPercentage) , score: this.rightToWorkExpirationCount, profilePics: profilePicsArray, ...updateStyleForProfilePic(this.rightToWorkExpirationPercentage)};
                default:
                    return task;
            }
        });

        // Calculate the average percentage of all tasks
        const totalPercentage = this.drivingCheckPercentage + this.rightToWorkCheckPercentage +
                                this.backgroundCheckPercentage + this.toxicologyCheckPercentage +
                                this.drivingLicenceExpirationPercentage + this.rightToWorkExpirationPercentage;

        const averagePercentage = Math.floor(totalPercentage / this.tasks.length);

        // Dynamically set the progress bar style based on the average percentage
        this.progressBarAllTask = `width: ${averagePercentage}%; background-color: ${getBarColor(averagePercentage)};`;

        this.adjustScoreValue();
    }

    adjustScoreValue(){
        for(let x in this.tasks){
            this.tasks[x].hideMore = false;
            if(this.tasks[x].score > 20){
                this.tasks[x].score = '+20'
            }

            if(this.tasks[x].score <= 2){
                this.tasks[x].score = ''
                this.tasks[x].hideMore = true;
            }
        }
    }

}