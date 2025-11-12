import { LightningElement, track, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import { updateRecord } from 'lightning/uiRecordApi';
// import GConnect_While_logo from '@salesforce/resourceUrl/GConnect_While_logo';
import GConnectLogo from '@salesforce/resourceUrl/GconnectLogo';

import HEADER_ICONS from '@salesforce/resourceUrl/Header_Icons';
import USER_ID from "@salesforce/user/Id";
import ORG_URL from '@salesforce/label/c.MC_Site_URL';
import PASSWORD_FIELD from '@salesforce/schema/User.Password__c';
import USERID_FIELD from '@salesforce/schema/User.Id';


import getAccountAndCompanyData from '@salesforce/apex/AccountMainContractorController.getAccountAndCompanyData';
import getAutoSettingFlags from '@salesforce/apex/ConnectAppController.getAutoSettingFlags';
import searchAccounts from '@salesforce/apex/AccountMainContractorController.searchAccounts';
import { loadStyle } from 'lightning/platformResourceLoader';
import globalStyle from '@salesforce/resourceUrl/globalStyle';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class HeaderMenuBar extends NavigationMixin(LightningElement) {

    globalStyleLoaded = false;
		ORG_URL = ORG_URL;
    // @track GConnectWhileLogo = GConnect_While_logo;
    @track GConnectWhileLogo = `${GConnectLogo}/Connect-Wordmark-Whiteout.png`;

    overviewIcon = `${HEADER_ICONS}/HeaderIcons/Overview.png`;
    contractorsIcon = `${HEADER_ICONS}/HeaderIcons/Contractors.png`;
    financesIcon = `${HEADER_ICONS}/HeaderIcons/Finances.png`;
    marketplaceIcon = `${HEADER_ICONS}/HeaderIcons/Marketplace.png`;
    notificaationIcon = `${HEADER_ICONS}/HeaderIcons/Notification.png`;
    settingsIcon = `${HEADER_ICONS}/HeaderIcons/Settings.png`;
    profilePic = `${HEADER_ICONS}/HeaderIcons/DefaultProfilePic.png`;
    dashboardIcon = `${HEADER_ICONS}/HeaderIcons/Dashboard.png`;
    complianceIcon = `${HEADER_ICONS}/HeaderIcons/Compliance.png`;
    documentsIcon = `${HEADER_ICONS}/HeaderIcons/Documents.png`;
    engagedIcon = `${HEADER_ICONS}/HeaderIcons/Engaged.png`;
    trackerIcon = `${HEADER_ICONS}/HeaderIcons/Tracker.png`;
    disengagedIcon = `${HEADER_ICONS}/HeaderIcons/Disengaged.png`;
    profileSettingIcon = `${HEADER_ICONS}/HeaderIcons/ProfileSetting.png`;
    logoutIcon = `${HEADER_ICONS}/HeaderIcons/Logout.png`;
    rotaManagemenIcon = `${HEADER_ICONS}/HeaderIcons/RotaManagemen.png`;

    @track menuSubMenuItems = [];
    @track subMenuList = [];
    @track subMenuAvaliable = false;

    @track activeDashboard = false;
    @track activeCompliance = false;
    @track activeDocuments = false;
    @track activeEngaged = false;
    @track activeTracker = false;
    @track activeDisengaged = false;
    @track activeRota = false;
    @track activeVehicle = false;


    @track visibleProfileDropdown = false;
    @track visibleSettingDropdown = false;
    @track visibleNewContractorModal = false;
    @track visibleSettingModal = false;

    @track globalSearchValue;
    @track accountData = [];
    @track contactData = [];
    @track companyData = [];

    @track currentEventMenu;

    @track currentContactId;

    @track parentMenuId;
    @track subMenuId;
    
    @track showPassword = false;
    @track newPassword = '';
    @track confirmPassword = '';
    @track errorMessage = '';


    @track searchValue = '';  // To track search input value
    @track accounts = [];     // To store the search results
    @track searchError;
    searchTimeout;         // To handle errors
    @track selectedAccountStatus = '';
    @track noResultsFound = false;

    @track currentAccountId;

    // Custom Setting Flags 
    @track isRotaDisabled =  false;
    @track isVehicleDisabled =  false;
    @track isDspPasswordDisabled =  false;

    @wire(CurrentPageReference)
    currentPageReference;
    currentMenuItem;

    engagedContractorStatuses = ['Engaged'];
    disEngagedContractorStatuses = ['Disengaged'];

    @wire(getAccountAndCompanyData, { userId: USER_ID })
    wiredData({ error, data }) {
        if (data) {
            
            this.accountData = data.accountData;
            this.contactData = data.contactData;
            this.companyData = data.companyData;
            let profileImage = this.companyData[0].DSP_Logo__c;
            this.profilePic = profileImage;
            this.currentContactId = this.contactData[0].Id;
            this.currentAccountId =  this.contactData[0].AccountId;

        } else if (error) {
            this.accountData = [];
            this.contactData = [];
            this.companyData = [];

        }
    }
    
    @wire(getAutoSettingFlags)
        wiredFlags({
            error,
            data
        }) {
            if (data) {
                this.isDspPasswordDisabled = data.isDspPasswordDisabled;
                this.isRotaDisabled = data.isRotaDisabled;
                this.isVehicleDisabled = data.isVehicleDisabled;

                this.menuSubMenuItems = this.menuSubMenuItems.map(tab => {
                if (tab.id === '3') {
                    return {
                        ...tab,
                        enabled: !this.isVehicleDisabled
                    };
                }
                if (tab.id === '4') {
                    return {
                        ...tab,
                        enabled: !this.isRotaDisabled
                    };
                }
                return tab;
            });
    
            } else if (error) {
                console.error(error);
            }
        }

    constructor() {
        super();

        this.menuSubMenuItems = [
            {
                id: '1',
                label: 'Overview',
                iconName: this.overviewIcon,
                selected: false,
                enabled: true,
                subMenu: [
                    { id: '101', label: 'Dashboard', iconName: this.dashboardIcon, selected: false }
                    // { id: '102', label: 'Compliance', iconName: this.complianceIcon, selected: false },
                    // { id: '103', label: 'Documents', iconName: this.documentsIcon, selected: false },
                ]
            },
            {
                id: '2',
                label: 'Contractors',
                iconName: this.contractorsIcon,
                selected: false,
                enabled: true,
                subMenu: [
                    { id: '201', label: 'Engaged Contractors', iconName: this.engagedIcon, selected: false },
                    { id: '202', label: 'Onboarding Tracker', iconName: this.trackerIcon, selected: false },
                    { id: '203', label: 'Disengaged', iconName: this.disengagedIcon, selected: false },
                ]
            },
            {
                id: '3',
                label: 'Vehicle Management',
                iconName: this.marketplaceIcon,
                selected: false,
                enabled: true,
                subMenu: []
            },// UnComment on 21-10-2025
            {
                id: '4',
                label: 'Rota Management',
                iconName: this.rotaManagemenIcon,
                selected: false, 
                enabled: true,
                subMenu: []    
            }// UnComment on 21-10-2025
            

        ];
    }

    connectedCallback() {
        Promise.all([
            
            loadStyle(this, `${globalStyle}/global.css`)
            
        ])
        
      .then(() => { })
      .catch(error => {
        console.error('Failed to load font CSS:', error);
      });
        
        const style = document.createElement('style');
        style.innerText = `
                    body {
                        font-size:14px !important; 
                        font-family: var(--color-font-primary) !important;
                    }

                    .cCenterPanel {
                        max-width: unset !important;
                        margin: unset !important;
                        padding: unset !important;
                    } 
                    .slds-col--padded {
                        padding: unset !important;
                    }
                    .searchBarMC .slds-button{
                        border: none; !important;
                    }
                    .eyes svg{
                        width: 18px !important;
                    }
        `;
        setTimeout(() => {
            this.template.querySelector('.overrideStyle').appendChild(style);
        }, 10);

        this.deactivateAllTab();

        if (this.currentPageReference.attributes.name == 'Home') {
            this.currentMenuItem = 'Dashboard';
            this.activeDashboard = true;
        }
        if (this.currentPageReference.attributes.name == 'Compliance__c') {
            this.currentMenuItem = 'Compliance';
            this.activeCompliance = true;
        }
        if (this.currentPageReference.attributes.name == 'disengaged__c') {
            this.currentMenuItem = 'Disengaged';
            this.activeDisengaged = true;
        }
        if (this.currentPageReference.attributes.name == 'Documents__c') {
            this.currentMenuItem = 'Documents';
            this.activeDocuments = true;
        }
        if (this.currentPageReference.attributes.name == 'Engaged_Contractors__c') {
            this.currentMenuItem = 'Engaged Contractors';
            this.activeEngaged = true;
        }
        if (this.currentPageReference.attributes.name == 'Onboarding_Tracker__c') {
            this.currentMenuItem = 'Onboarding Tracker';
            this.activeTracker = true;
        }
        if (this.currentPageReference.attributes.name == 'Rota__c') {
            this.currentMenuItem = 'Rota Management';
            this.activeRota = true;
        }
        if (this.currentPageReference.attributes.name == 'Vehicle_Management__c') {
            this.currentMenuItem = 'Vehicle Management';
            this.activeVehicle = true;
        }

        if (this.activeDashboard || this.activeCompliance || this.activeDocuments) {
            setTimeout(() => {
                const subMenu = this.template.querySelector('.subMenuBar');

                if (subMenu) {
                    subMenu.style.padding = '10px 13.9rem'; // Add padding inline
                }

            }, 0.1);
        }
        if (this.activeEngaged || this.activeTracker || this.activeDisengaged) {
            setTimeout(() => {
                const subMenu = this.template.querySelector('.subMenuBar');

                if (subMenu) {
                    subMenu.style.padding = '10px 15.9rem'; // Add padding inline
                }

            }, 0.1);
        }


        document.addEventListener('click', this.handleOutsideClick.bind(this));

        let parentLabel = null;
        this.parentMenuId = null;
        this.subMenuId = null;
        this.subMenuList = [];
        this.subMenuAvaliable = false;

        for (let item of this.menuSubMenuItems) {

            // Case 1: Item has submenus
            if (item.subMenu && item.subMenu.length > 0) {
                const foundSub = item.subMenu.find(subItem => subItem.label === this.currentMenuItem);
                if (foundSub) {
                    parentLabel = item.label;
                    this.parentMenuId = item.id;
                    this.subMenuId = foundSub.id;
                    item.selected = true;
                    this.subMenuList = item.subMenu;
                    this.subMenuAvaliable = true;
                    break; // ✅ stop loop once found
                } else {
                    item.selected = false;
                }
            } 
            // Case 2: Item has NO submenus → direct match
            else if (item.label === this.currentMenuItem) {
                parentLabel = item.label;
                this.parentMenuId = item.id;
                this.subMenuId = null;
                item.selected = true;
                this.subMenuList = [];
                this.subMenuAvaliable = false;
                break; // ✅ stop loop once found
            } 
            else {
                item.selected = false;
            }
        }
        

    }

    renderedCallback() {
        
        if (this.parentMenuId != null && this.subMenuId != null) {

            setTimeout(() => {
                const element = this.template.querySelector('[data-id="' + this.parentMenuId + '"]');

                if (element) {
                    element.classList.add('menuActive');
                } else {
                    console.log('Element not found');
                }

                const subelement = this.template.querySelector('[data-id="' + this.subMenuId + '"]');
                if (subelement) {
                    subelement.classList.add('hoverSubItems');
                    const iconImage = subelement.querySelector('.icon-image-smenu');
                    if (iconImage) {
                        iconImage.classList.add('whiteIcon'); // replace 'your-new-class' with the class you want to add
                    } else {
                        console.log('icon-image-smenu not found inside subelement');
                    }
                } else {
                    console.log('SubElement not found');
                }
            }, 10);

        }else if(this.parentMenuId != null){
            setTimeout(() => {
                const element = this.template.querySelector('[data-id="' + this.parentMenuId + '"]');

                if (element) {
                    element.classList.add('menuActive');
                } else {
                    console.log('Element not found');
                }

            }, 10);
        }
        

        // if (this.globalStyleLoaded) return;
        //     this.globalStyleLoaded = true;

        //     loadStyle(this, `${globalStyle}/global.css`)
        //     .then(() => console.log('Global styles loaded successfully'))
        //     .catch(error => console.error('Error loading global styles:', error));
  

    }

    handleNavItemClick(event) {
        this.parentMenuId = null;
        this.subMenuId = null;
        let selectedNavId = event.currentTarget.dataset.id;
        
        const menuItems = this.template.querySelectorAll('.menuList');
        menuItems.forEach(item => item.classList.remove('menuActive'));
        event.currentTarget.classList.add('menuActive');
        
        this.currentEventMenu = event.currentTarget;
        this.menuSubMenuItems = this.menuSubMenuItems.map(item => ({
            ...item,
            selected: item.id === selectedNavId
        }));
        let selectedItem = this.menuSubMenuItems.find(item => item.id === selectedNavId);

        if (selectedItem && selectedItem.selected) {
            // this.subMenuAvaliable = true;
            // this.subMenuList = selectedItem.subMenu;
            if (selectedItem.subMenu && selectedItem.subMenu.length > 0) {
                this.subMenuAvaliable = true;
                this.subMenuList = selectedItem.subMenu;
            } else {
                this.subMenuAvaliable = false;
                this.subMenuList = [];
            }
            if (selectedItem.subMenu && selectedItem.subMenu.length > 0) {
                if (selectedItem.label == 'Overview') {

                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: {
                            name: 'Home'
                        }
                    });

                }
                if (selectedItem.label == 'Contractors') {

                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: {
                            name: 'Engaged_Contractors__c'
                        }
                    });
                }
                
            }
            
                if (selectedItem.label == 'Rota Management') {
                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: { 
                            name: 'Rota__c' 
                        } 
                    });
                    
                }

                if (selectedItem.label === 'Vehicle Management') {
                    this[NavigationMixin.Navigate]({
                        type: 'comm__namedPage',
                        attributes: { 
                            name: 'Vehicle_Management__c' 
                        } 
                    });
                }

                // UnComment on 21-10-2025// Commented On 16-10-2025 for Deduction and Incident to PROD
                // if (selectedItem.label == 'Finances') {
                //     this[NavigationMixin.Navigate]({
                //         type: 'comm__namedPage',
                //         attributes: {
                //             name: 'Finances__c'
                //         }
                //     });
                // }
                // if (selectedItem.label == 'Marketplace') {
                //     this[NavigationMixin.Navigate]({
                //         type: 'comm__namedPage',
                //         attributes: {
                //             name: 'Marketplace__c'
                //         }
                //     });
                // }
             
         
            
           
        } else {
            this.subMenuAvaliable = false;
            this.subMenuList = [];
        }


    }
   

    handleSubMenuClick(event) {

        let selectedTab = event.currentTarget.dataset.selectedmenu;

        if (selectedTab != this.currentMenuItem) {
            if (selectedTab === 'Dashboard') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Home'
                    }
                });
            } else if (selectedTab === 'Compliance') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Compliance__c'
                    }
                });
            } else if (selectedTab === 'Documents') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Documents__c'
                    }
                });
            } else if (selectedTab === 'Engaged Contractors') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Engaged_Contractors__c'
                    }
                });
            } else if (selectedTab === 'Onboarding Tracker') {

                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'Onboarding_Tracker__c'
                    }
                });

            } else if (selectedTab === 'Disengaged') {
                this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: {
                        name: 'disengaged__c'
                    }
                });
            }  else if (selectedTab === 'Rota Management') {
                    this[NavigationMixin.Navigate]({
                    type: 'comm__namedPage',
                    attributes: { 
                        name: 'Rota__c' 
                    } 
                });
            }
        }


    }

    deactivateAllTab() {
        this.activeDashboard = false;
        this.activeCompliance = false;
        this.activeDocuments = false;
        this.activeEngaged = false;
        this.activeTracker = false;
        this.activeDisengaged = false;
        this.activeRota = false;
    }

    handleProfileClick(event) {
        event.stopPropagation();
        this.visibleProfileDropdown = !this.visibleProfileDropdown;

        if (this.visibleSettingDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleSettingDropdown = false;
        }
    }

    handleSettingIconClick(event) {
        event.stopPropagation();
        this.visibleSettingDropdown = !this.visibleSettingDropdown;

        if (this.visibleProfileDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleProfileDropdown = false;
        }
    }

    // Global Search Handling ---------------------------------------------------------------------------------------------
   

    onSearchTermChange(event) {
        this.globalSearchValue = event.target.value;
    }

    

    // New Contractor --------------------------------------------------------------------------------------------------------
    handleAddContractor(event) {
        this.visibleNewContractorModal = true;
    }

    handleFinished(event) {
        this.visibleNewContractorModal = false;
    }

    closeModal() {
        this.visibleNewContractorModal = false;
    }


    handleOutsideClick(event) {
        if (this.visibleProfileDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleProfileDropdown = false;
        }

        if (this.visibleSettingDropdown && !this.template.querySelector('.dropdownMenu').contains(event.target)) {
            this.visibleSettingDropdown = false;
        }

        const searchListElement = this.template.querySelector('.search_list');
        const searchInputElement = this.template.querySelector('lightning-input'); 

        if (searchListElement && !searchListElement.contains(event.target) && (!searchInputElement || !searchInputElement.contains(event.target))) {
            
            this.accounts = [];
            this.noResultsFound = false;
            this.searchValue = '';
        }
    }

    handleLogout(event) {
        event.preventDefault();
				let redirectURL =  this.ORG_URL + "/secur/logout.jsp";
				window.location.href = redirectURL;
    }

    disconnectedCallback() {
        document.removeEventListener('click', this.handleOutsideClick.bind(this));
    }


    // ------------------------------------------------ Search Feature start ------------------------------------------------ 


    handleSearchTermChange(event) {
        this.searchValue = event.target.value.trim();

        if (this.searchTimeout) {
            clearTimeout(this.searchTimeout);
        }

        this.searchTimeout = setTimeout(() => {
            this.searchAccounts();
        }, 300);
    }

    searchAccounts() { 
        
        if (this.searchValue) {
            searchAccounts({ searchTerm: this.searchValue, recordId: this.currentAccountId })
                .then((result) => {
                    
                    this.accounts = result;
                    this.searchError = undefined;
                })
                .catch((error) => {
                    this.searchError = error;
                    this.accounts = [];
                });
        } else {
            this.accounts = [];
        }
    }

    handleAccountClick(event) {

        const accountName = event.currentTarget.dataset.name;        
        const accountStatus = event.currentTarget.dataset.status;
        this.selectedAccountStatus = accountStatus;

        if (this.engagedContractorStatuses.includes(this.selectedAccountStatus)) {


            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Engaged_Contractors__c'
                },
                 // Global Search
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        } else if (this.disEngagedContractorStatuses.includes(this.selectedAccountStatus)) {

            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'disengaged__c'
                },
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        }
        else {

            this[NavigationMixin.Navigate]({
                type: 'comm__namedPage',
                attributes: {
                    name: 'Onboarding_Tracker__c'
                },
                state: {
                    name: accountName
                }
            });
            this.accounts = [];
            this.searchValue = '';

        }
    }

    get noResultsFound() {
        return this.searchValue && this.accounts.length === 0 && !this.error;
    }

    // ------------------------------------------------ Search Feature End ------------------------------------------------ 

    // ------------------------------------------------ Settings Feature Start ------------------------------------------------ 
    // independent toggle states
    pinFieldType1 = 'password';
    eyeIcon1 = 'utility:preview';
    pinFieldType2 = 'password';
    eyeIcon2 = 'utility:preview';


    handleSettings(){
        this.visibleSettingModal = true;
    } // UnComment on 21-10-2025// // Commented On 16-10-2025 for Deduction and Incident to PROD

    handleCloseSettings(){
        this.visibleSettingModal = false;
    } // UnComment on 21-10-2025 // // Commented On 16-10-2025 for Deduction and Incident to PROD

    // --- TOGGLE ICONS ---

    allowOnlyNumbers(event) {
        const charCode = event.which ? event.which : event.keyCode;
        // Only allow 0–9
        if (charCode < 48 || charCode > 57) {
            event.preventDefault();
        }
    }

    allowOnlyNumbersOnPaste(event) {
        let pasteData = (event.clipboardData || window.clipboardData).getData('text');
        if (!/^\d+$/.test(pasteData)) {
            event.preventDefault();
        }
    }

    togglePinVisibility1() {
        if (this.pinFieldType1 === 'password') {
            this.pinFieldType1 = 'text';
            this.eyeIcon1 = 'utility:hide';
        } else {
            this.pinFieldType1 = 'password';
            this.eyeIcon1 = 'utility:preview';
        }
    }

    togglePinVisibility2() {
        if (this.pinFieldType2 === 'password') {
            this.pinFieldType2 = 'text';
            this.eyeIcon2 = 'utility:hide';
        } else {
            this.pinFieldType2 = 'password';
            this.eyeIcon2 = 'utility:preview';
        }
    }

    handleNewPasswordChange(event) {
        this.newPassword = event.target.value;
    }
    handleConfirmPasswordChange(event) {
        this.confirmPassword = event.target.value;
    }

    
    handleSavePassword() {

        const newPassword = this.newPassword || '';

        // --- VALIDATION: must be exactly 4 digits ---
        if (!/^\d{4}$/.test(newPassword)) {
            this.errorMessage = 'PIN must be exactly 4 digits (0-9).';
            return;
        }

        if (newPassword !== this.confirmPassword) {
            this.errorMessage = 'PIN and Confirm PIN do not match.';
            return;
        }

        // --- CLEAR ERROR ---
        this.errorMessage = '';

        // --- SAVE TO BACKEND ---
        const fields = {};
        fields[PASSWORD_FIELD.fieldApiName] = this.newPassword;
        fields[USERID_FIELD.fieldApiName] = USER_ID;

        const recordInput = { fields };

        updateRecord(recordInput)
            .then(() => {
                this.showToast('Success', 'PIN applied successfully', 'success');
                this.handleCloseSettings();
            })
            .catch(error => {
                this.showToast('Error', 'Error updating PIN: ' + error.body.message, 'error');
            });
    }


    showToast(title, message, variant) {
        this.dispatchEvent(
            new ShowToastEvent({
                title,
                message,
                variant
            })
        );
    }

    handleCloseSettings() {
        this.newPassword = '';
        this.confirmPassword = '';
        this.errorMessage = '';
        this.visibleSettingModal = false;
    }

    // ------------------------------------------------ Settings Feature End ------------------------------------------------ 

}